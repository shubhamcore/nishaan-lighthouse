import 'dart:convert';

typedef Record = Map<String, dynamic>;

const researchTools = <String, String>{
  'discover_nearby': 'Search Wikipedia for places near the approved centre.',
  'expand_nearby': 'Ask for more nearby candidates inside the approved radius.',
  'lookup_records':
      'Read typed, cited Wikidata statements for discovered places.',
  'read_accounts':
      'Read article introductions for explicit founding-year accounts. Prioritize place IDs relevant to the goal or with missing dates.',
  'check_register': 'Check the independent UNESCO World Heritage register.',
  'check_local_inventory':
      'Read curated institutional and historical references for nearby places.',
  'compare_evidence': 'Compare typed assertions and check place identities.',
  'read_snapshot': 'Read the labelled local sample archive.',
  'request_clarification':
      'Ask for a new centre or radius when coverage is empty.',
  'finish_research': 'Return checked evidence for human review.',
};

const researchStepLimit = 8;
const researchModelLimit = 3;

/// Durable, bounded observation journal. Input text and tool output never grant permissions.
class ResearchState {
  final Record data;
  ResearchState(this.data);

  List get steps => data.putIfAbsent('steps', () => <Record>[]) as List;
  bool attempted(String tool) => steps.any((step) => step['tool'] == tool);
  List<Record> records(String key) =>
      (data[key] as List? ?? const []).cast<Record>();

  int recoverBudget(int remaining) {
    if (data.remove('pendingModel') == true) {
      remaining--;
      data['modelDisabled'] = true;
      data['requestCountIncomplete'] = true;
    }
    if (steps.isEmpty || steps.last['outcome'] != 'started') {
      return remaining.clamp(0, 16);
    }
    final step = steps.last as Map;
    if (const {
      'discover_nearby',
      'lookup_records',
      'expand_nearby',
      'read_accounts',
      'check_register',
    }.contains(step['tool'])) {
      step['outcome'] = 'interrupted';
      data['requestCountIncomplete'] = true;
      remaining -= 2;
    } else {
      // The result never committed. A local read or comparison can be repeated.
      steps.removeLast();
    }
    return remaining.clamp(0, 16);
  }

  List<String> available(String mode) {
    final hasPlaces = records('nearby').isNotEmpty;
    final compared = attempted('compare_evidence');
    final hasResults = records('checked').isNotEmpty;
    final hasReferences = records('references').isNotEmpty;
    final referenceEligible =
        data['referenceEligible'] == true && mode == 'live';
    final choices = <String>[
      if (!compared && mode == 'live') ...[
        'discover_nearby',
        if (steps.any(
              (step) =>
                  step['tool'] == 'discover_nearby' &&
                  step['outcome'] == 'complete',
            ) &&
            !attempted('lookup_records') &&
            records('nearby').length < 5)
          'expand_nearby',
        if (hasPlaces) 'lookup_records',
        if (hasPlaces) 'read_accounts',
        'check_register',
        if (referenceEligible) 'check_local_inventory',
      ],
      if (!compared &&
          (mode == 'sample' ||
              (!hasPlaces &&
                  !hasReferences &&
                  records('register').isEmpty &&
                  attempted('discover_nearby') &&
                  attempted('check_register'))))
        'read_snapshot',
      if ((!referenceEligible || attempted('check_local_inventory')) &&
          (attempted('read_snapshot') ||
              (attempted('discover_nearby') &&
                  attempted('check_register') &&
                  (hasReferences ||
                      records('register').isNotEmpty ||
                      (hasPlaces && attempted('lookup_records'))))))
        'compare_evidence',
      if (compared && hasResults) 'finish_research',
      if (compared && !hasResults) 'request_clarification',
    ];
    return choices.where((tool) => !attempted(tool)).toList();
  }

  String selectLocally(List<String> allowed) {
    for (final tool in [
      if (data['focus'] == 'architecture') 'check_register',
      'discover_nearby',
      'expand_nearby',
      'lookup_records',
      if (data['focus'] == 'history' || data['compareDates'] == true)
        'read_accounts',
      'check_register',
      'check_local_inventory',
      'read_snapshot',
      'compare_evidence',
      'request_clarification',
      'finish_research',
    ]) {
      if (allowed.contains(tool)) return tool;
    }
    throw StateError('No eligible research action');
  }

  Record summary() => {
    'focus': data['focus'],
    'ordering': data['order'],
    'observations': steps,
    'nearbyPlaces': records('nearby').length,
    'typedRecords': records('records').length,
    'articleAccounts': records('accounts').length,
    'institutionalMatches': records('register').length,
    'localReferences': records('references').length,
    'checkedCards': records('checked').length,
    'candidates': [
      for (final place in records('nearby').take(12))
        {
          'id': place['qid'],
          'title': place['title'],
          'description': place['description'],
          'hasTypedDate': records('records').any(
            (row) =>
                row['qid'] == place['qid'] &&
                (row['years'] as List? ?? []).isNotEmpty,
          ),
        },
    ],
  };
}

({String name, List<String> placeIds}) parseResearchAction(
  Record response,
  List<String> allowed,
  List<String> eligibleIds,
) {
  try {
    final calls = response['choices'][0]['message']['tool_calls'] as List;
    final call = calls.single as Map;
    final fn = call['function'] as Map;
    final name = fn['name'] as String;
    final arguments = fn['arguments'];
    final args = arguments is String ? jsonDecode(arguments) : arguments;
    if (call['type'] != 'function' || !allowed.contains(name) || args is! Map) {
      throw const FormatException();
    }
    if (args.isEmpty) return (name: name, placeIds: <String>[]);
    final ids = args['place_ids'];
    if (name != 'read_accounts' ||
        args.length != 1 ||
        ids is! List ||
        ids.isEmpty ||
        ids.length > 5 ||
        ids.toSet().length != ids.length ||
        ids.any((id) => id is! String || !eligibleIds.contains(id))) {
      throw const FormatException();
    }
    return (name: name, placeIds: ids.cast<String>());
  } catch (_) {
    throw const FormatException('Disallowed or malformed research tool call');
  }
}

String parseResearchCall(Record response, List<String> allowed) =>
    parseResearchAction(response, allowed, const []).name;
