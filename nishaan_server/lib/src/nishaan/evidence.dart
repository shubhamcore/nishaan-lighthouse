import 'dart:convert';

import 'domain.dart';
import 'research_policy.dart';

List<int> articleInception(String title, Object? extract) {
  if (extract is! String || title.isEmpty) return [];
  // Only cite explicit founding language attached to the subject. Construction,
  // opening, designation and earlier structures are different events.
  final subject = RegExp.escape(title.replaceAll(RegExp(r' \([^)]*\)$'), ''));
  final expression = RegExp(
    '(?:^|[.!?] +)(?:The )?$subject (?:was founded|was established) in (\\d{4})(?![\\d–-]| BC| BCE)',
    caseSensitive: false,
  );
  return expression
      .allMatches(extract)
      .map((m) => int.parse(m[1]!))
      .toSet()
      .toList();
}

List<Record> parseRegister(List rows, double lat, double lon, int radius) {
  final places = <Record>[];
  for (final row in rows.whereType<Map>()) {
    final id = row['id_no']?.toString();
    final property = row['name_en'];
    final year = int.tryParse(row['date_inscribed']?.toString() ?? '');
    if (id == null ||
        !RegExp(r'^\d{1,6}$').hasMatch(id) ||
        property is! String ||
        property.trim().isEmpty ||
        property.length > 200 ||
        year == null ||
        year < 1978 ||
        year > DateTime.now().year) {
      continue;
    }
    dynamic components;
    final raw = row['components_list'];
    if (raw is String) {
      try {
        components = jsonDecode(raw);
      } on FormatException {
        continue;
      }
    }
    final points = <Record>[];
    if (components is List && components.isNotEmpty) {
      for (final point in components.whereType<Map>()) {
        final ref = point['ref'];
        if (ref is! String ||
            !RegExp(r'^\d{1,6}[a-z]*(?:-\d{1,5})?$').hasMatch(ref)) {
          continue;
        }
        final isComponent = components.length > 1 || ref.contains('-');
        points.add({
          'key': isComponent ? ref : id,
          'latitude': point['latitude'],
          'longitude': point['longitude'],
          'title': ref == '1321rev-014' ? 'Capitol Complex' : point['name'],
          if (isComponent) 'component': ref,
        });
      }
    } else {
      final geometry = row['coordinates'];
      final path = geometry is Map ? geometry['geometry'] : null;
      final coords = path is Map && path['type'] == 'Point'
          ? path['coordinates']
          : null;
      final pair = coords is String
          ? coords.trim().split(RegExp(r'\s+'))
          : coords;
      if (pair is List && pair.length == 2) {
        points.add({
          'key': id,
          'latitude': pair[1],
          'longitude': pair[0],
          'title': property,
        });
      }
    }
    for (final point in points) {
      final a = double.tryParse(point['latitude']?.toString() ?? '');
      final b = double.tryParse(point['longitude']?.toString() ?? '');
      final title = point['title'];
      if (a == null ||
          b == null ||
          !a.isFinite ||
          !b.isFinite ||
          a.abs() > 90 ||
          b.abs() > 180 ||
          title is! String ||
          title.trim().isEmpty ||
          title.length > 200) {
        continue;
      }
      final distance = distanceMeters(lat, lon, a, b);
      if (distance > radius) continue;
      final component = point['component'];
      final category =
          const {'Cultural', 'Natural', 'Mixed'}.contains(row['category'])
          ? row['category']
          : 'Heritage';
      places.add({
        'qid': 'U${point['key']}',
        'title': title.trim(),
        if (point['key'] == '1321rev-014')
          'aliases': [
            'Chandigarh Capitol Complex',
            'Capitol Complex, Chandigarh',
          ],
        if (id == '231' && component == null) 'aliases': ['Red Fort'],
        'property': property,
        'latitude': a,
        'longitude': b,
        'distanceMeters': distance.round(),
        'description': component == null
            ? 'UNESCO World Heritage property ($category)'
            : 'Component of the UNESCO World Heritage property "$property"',
        'designationYear': year,
        'registerId': id,
        'sourceMode': 'institutional_live',
        'source':
            'https://whc.unesco.org/en/list/$id/${component == null ? '' : 'maps/'}',
      });
    }
  }
  return places;
}

Record citation(
  String publisher,
  String source,
  String quality,
  Object value,
) => {
  'publisher': publisher,
  'url': source,
  'quality': quality,
  'value': value,
};

List<Record> yearCitations(
  Object? values,
  String publisher,
  String source,
  String quality,
) => [
  for (final year
      in (values is List ? values : const []).whereType<int>().toSet())
    if (year > 0 && year <= DateTime.now().year)
      citation(publisher, source, quality, year),
];

Record compareInception(List<Record> accounts) {
  final values = accounts.map((a) => a['value']).toSet();
  return {
    'label': 'Founding or inception year',
    'status': values.length > 1 ? 'conflicting' : 'attributed',
    'citations': accounts,
  };
}

bool communityContextMatches(Record place, String submittedUrl) {
  if (const {'snapshot', 'archival_reference'}.contains(place['sourceMode'])) {
    return false;
  }
  final submitted = Uri.parse(submittedUrl).removeFragment();
  for (final claim in (place['claims'] as List? ?? const []).whereType<Map>()) {
    if (claim['retrieval'] == 'curated_reference') continue;
    for (final citation
        in (claim['citations'] as List? ?? const []).whereType<Map>()) {
      final url = citation['url'];
      if (url is String && Uri.tryParse(url)?.removeFragment() == submitted) {
        return true;
      }
    }
  }
  return false;
}

String _identity(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

List<String> _terms(String text) => RegExp(
  r'[\p{L}\p{N}]+',
  unicode: true,
).allMatches(text.toLowerCase()).map((match) => match[0]!).toList();

int goalRelevance(Record place, String goal) {
  const generic = {
    'find',
    'show',
    'compare',
    'check',
    'near',
    'about',
    'the',
    'and',
    'for',
    'of',
    'within',
    'what',
    'which',
    'was',
    'where',
    'dates',
    'history',
    'heritage',
    'world',
    'designation',
    'architecture',
    'site',
    'sites',
  };
  final title = _terms(place['title'] as String? ?? '');
  final content = title
      .where((word) => word.length > 2 && !generic.contains(word))
      .toSet();
  final goalTerms = _terms(goal);
  final match = goalTerms.toSet().intersection(content).length;
  final phrase = ' ${goalTerms.join(' ')} '.contains(' ${title.join(' ')} ');
  return match + (content.length >= 2 && phrase ? 8 : 0);
}

bool _institutional(Record place) =>
    place['institutionalMatch'] == true ||
    place['sourceMode'] == 'institutional_live';

/// A separately applied structural audit. This checks the output contract and
/// consistency of sources, never the real-world truth of historical claims.
List<Record> verifyResearchOutput(
  List<Record> cards,
  double lat,
  double lon,
  int radius,
) {
  final seen = <String>{};
  return cards.where((card) {
    final id = card['qid'];
    final source = card['source'];
    final a = card['latitude'];
    final b = card['longitude'];
    final claims = card['claims'];
    if (id is! String ||
        source is! String ||
        !validSourceUrl(source) ||
        a is! double ||
        b is! double ||
        !a.isFinite ||
        !b.isFinite ||
        a.abs() > 90 ||
        b.abs() > 180 ||
        distanceMeters(lat, lon, a, b) > radius ||
        claims is! List ||
        claims.isEmpty) {
      return false;
    }
    for (final claim in claims) {
      if (claim is! Map || claim['label'] is! String) return false;
      final citations = claim['citations'];
      if (citations is! List ||
          citations.isEmpty ||
          citations.any(
            (citation) =>
                citation is! Map ||
                citation['url'] is! String ||
                !validSourceUrl(citation['url'] as String) ||
                citation['value'] == null,
          )) {
        return false;
      }
      if (claim['status'] == 'conflicting' &&
          citations.map((citation) => citation['value']).toSet().length < 2) {
        return false;
      }
    }
    return seen.add(id);
  }).toList();
}

List<Record> comparePlaces(
  ResearchState state,
  double lat,
  double lon,
  int radius,
) {
  final candidates = <String, Record>{};
  final registry = state.records('register');
  final articleYears = {
    for (final row in state.records('accounts')) row['qid']: row['years'],
  };
  for (final raw in [
    ...state.records('snapshot'),
    ...state.records('nearby'),
    ...state.records('records'),
  ]) {
    final place = checkCandidate(
      raw,
      lat,
      lon,
      radius,
      requireCrosscheck: raw['sourceMode'] == 'live',
    );
    if (place == null) continue;
    final mode = place['sourceMode'];
    final source = place['source'] as String;
    final wiki = mode == 'wikipedia_only';
    final publisher = wiki ? 'Wikipedia' : 'Wikidata';
    final quality = mode == 'snapshot'
        ? 'sample'
        : wiki
        ? 'secondary'
        : 'community dataset';
    final facts = <Record>[
      {
        'label': 'Place description',
        'status': 'attributed',
        'citations': [
          citation(publisher, source, quality, place['description'] as String),
        ],
      },
    ];
    if (mode == 'live' &&
        raw['wikiUrl'] is String &&
        validSourceUrl(raw['wikiUrl'] as String)) {
      facts.add({
        'label': 'Published coordinates',
        'status': 'compared',
        'citations': [
          citation(
            'Wikidata',
            source,
            'community dataset',
            '${raw['latitude']}, ${raw['longitude']}',
          ),
          citation(
            'Wikipedia',
            raw['wikiUrl'] as String,
            'related Wikimedia source',
            '${raw['wikiLatitude']}, ${raw['wikiLongitude']}',
          ),
        ],
      });
    }
    final accounts = yearCitations(
      wiki ? articleYears[raw['qid']] ?? raw['years'] : raw['years'],
      publisher,
      source,
      quality,
    );
    final wikiUrl = raw['wikiUrl'];
    if (mode == 'live' && wikiUrl is String && validSourceUrl(wikiUrl)) {
      accounts.addAll(
        yearCitations(
          articleYears[raw['qid']] ?? raw['wikiYears'],
          'Wikipedia',
          wikiUrl,
          'secondary',
        ),
      );
    }
    if (accounts.isNotEmpty) {
      final verdict = compareInception(accounts);
      facts.add(verdict);
      place['conflictingYears'] = verdict['status'] == 'conflicting';
      place['inception'] = place['conflictingYears'] == true
          ? null
          : accounts.first['value'];
    }
    place['claims'] = facts;
    place['evidenceLabel'] = mode == 'snapshot'
        ? 'Sample evidence'
        : place['conflictingYears'] == true
        ? 'Historical accounts disagree'
        : 'Attributed evidence';
    candidates[place['qid'] as String] = place;
  }
  for (final entry in registry) {
    final source = entry['source'] as String;
    final year = entry['designationYear'] as int;
    final identities = <String>{
      _identity(entry['title'] as String),
      for (final alias
          in (entry['aliases'] as List? ?? const []).whereType<String>())
        _identity(alias),
    };
    final claim = <String, dynamic>{
      'label': 'World Heritage inscription year',
      'status': 'institutional',
      'citations': [
        citation(
          'UNESCO World Heritage Centre',
          source,
          'institutional register',
          year,
        ),
      ],
      'scope': entry['property'],
    };
    final matches = candidates.values
        .where(
          (place) =>
              place['sourceMode'] != 'snapshot' &&
              identities.contains(_identity(place['title'] as String)) &&
              distanceMeters(
                    place['latitude'] as double,
                    place['longitude'] as double,
                    entry['latitude'] as double,
                    entry['longitude'] as double,
                  ) <=
                  350,
        )
        .toList();
    if (matches.length == 1) {
      final match = matches.single;
      (match['claims'] as List).add(claim);
      match['institutionalMatch'] = true;
      if (match['conflictingYears'] != true) {
        match['evidenceLabel'] = 'Institutional listing matched';
      }
    } else {
      candidates[entry['qid'] as String] = {
        ...entry,
        'claims': [claim],
        'evidenceLabel': 'Institutional listing',
      };
    }
  }
  for (final reference in state.records('references')) {
    final refQid = reference['qid'];
    final distance = distanceMeters(
      lat,
      lon,
      reference['latitude'] as double,
      reference['longitude'] as double,
    );
    if (distance > radius) continue;
    final claims = [
      for (final claim in (reference['claims'] as List).cast<Record>())
        {...claim, 'retrieval': 'curated_reference'},
    ];
    final place = candidates[refQid];
    if (place != null && place['sourceMode'] != 'snapshot') {
      (place['claims'] as List).addAll(claims);
    } else {
      candidates[refQid as String] = {
        ...reference,
        'claims': claims,
        'source': claims.first['citations'][0]['url'],
        'distanceMeters': distance.round(),
        'sourceMode': 'archival_reference',
      };
    }
    final card = candidates[refQid]!;
    final disputed = claims.any((claim) => claim['status'] == 'conflicting');
    card['hasCuratedReference'] = true;
    if (disputed) {
      card['conflictingYears'] = true;
      card['evidenceLabel'] = 'Historical accounts disagree';
    } else {
      card['evidenceLabel'] ??= 'Curated reference';
    }
  }
  final live = candidates.values.any((p) => p['sourceMode'] != 'snapshot');
  final places = candidates.values
      .where((p) => !live || p['sourceMode'] != 'snapshot')
      .toList();
  final focus = state.data['focus'] as String;
  final compareDates = state.data['compareDates'] == true;
  final goal = state.data['goalText'] as String? ?? '';
  final seeksRegister = RegExp(
    r'\b(unesco|inscription|world heritage|heritage designation|official register)\b',
    caseSensitive: false,
  ).hasMatch(goal);
  final relevanceById = {
    for (final p in places) p['qid']: goalRelevance(p, goal),
  };
  places.sort((a, b) {
    if (state.data['order'] != 'distance') {
      final named = relevanceById[b['qid']]!.compareTo(
        relevanceById[a['qid']]!,
      );
      if (named != 0) return named;
      final institution = (_institutional(b) ? 1 : 0).compareTo(
        _institutional(a) ? 1 : 0,
      );
      if (seeksRegister && institution != 0) return institution;
      if (compareDates) {
        final dispute = (b['conflictingYears'] == true ? 1 : 0).compareTo(
          a['conflictingYears'] == true ? 1 : 0,
        );
        if (dispute != 0) return dispute;
      }
      final relevance = relevanceScore(
        b,
        focus,
      ).compareTo(relevanceScore(a, focus));
      if (relevance != 0) return relevance;
      if (institution != 0) return institution;
    }
    final distance = (a['distanceMeters'] as int).compareTo(
      b['distanceMeters'] as int,
    );
    return distance != 0
        ? distance
        : (a['qid'] as String).compareTo(b['qid'] as String);
  });
  return places.take(4).toList();
}
