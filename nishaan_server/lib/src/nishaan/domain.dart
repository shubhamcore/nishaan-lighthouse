import 'dart:convert';
import 'dart:math' as math;
import 'dart:io' show InternetAddress;

/// Input and policy logic is independent of the model, UI and network.
class InputError implements Exception {
  final String message;
  InputError(this.message);
  @override
  String toString() => message;
}

const presets = <String, Map<String, Object>>{
  'chandigarh': {
    'name': 'Chandigarh · Capitol area',
    'lat': 30.75,
    'lon': 76.81,
  },
  'ludhiana': {'name': 'Ludhiana · city centre', 'lat': 30.91, 'lon': 75.85},
  'amritsar': {'name': 'Amritsar · old city', 'lat': 31.62, 'lon': 74.88},
  'delhi': {'name': 'New Delhi · India Gate', 'lat': 28.61, 'lon': 77.23},
};

String cleanText(
  Object? v, {
  required String label,
  int min = 1,
  int max = 200,
}) {
  if (v is! String) throw InputError('$label must be text.');
  final t = v
      .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
      .trim();
  if (t.length < min || t.length > max) {
    throw InputError('$label must contain $min–$max characters.');
  }
  return t;
}

Map<String, dynamic> normalizeTask(Map<String, dynamic> input) {
  final goal = cleanText(input['goal'], label: 'Goal', min: 5, max: 200);
  final region = input['region'];
  if (region is! String ||
      (!presets.containsKey(region) && region != 'custom')) {
    throw InputError('Choose a supported place or custom coordinates.');
  }
  final mode = input['mode'];
  if (mode != 'live' && mode != 'sample') {
    throw InputError('Mode must be live or sample.');
  }
  if (input['useAi'] is! bool || input['simulateFailure'] is! bool) {
    throw InputError(
      'AI consent and failure simulation must be true or false.',
    );
  }
  final r = input['radius'];
  if (r is! int || r < 500 || r > 10000) {
    throw InputError(
      'Radius must be an integer between 500 and 10,000 metres.',
    );
  }
  double lat, lon;
  String area;
  if (region == 'custom') {
    final a = input['latitude'], b = input['longitude'];
    if (a is! num ||
        b is! num ||
        !a.isFinite ||
        !b.isFinite ||
        a < -90 ||
        a > 90 ||
        b < -180 ||
        b > 180) {
      throw InputError('Enter valid latitude and longitude.');
    }
    // Never persist a raw device location: a user-supplied search centre is rounded.
    lat = double.parse(a.toStringAsFixed(2));
    lon = double.parse(b.toStringAsFixed(2));
    area = 'Custom approximate area';
  } else {
    final p = presets[region]!;
    lat = p['lat'] as double;
    lon = p['lon'] as double;
    area = p['name'] as String;
  }
  return {
    'goal': goal,
    'region': region,
    'area': area,
    'latitude': lat,
    'longitude': lon,
    'radius': r,
    'mode': mode,
    'useAi': input['useAi'],
    'simulateFailure': input['simulateFailure'],
  };
}

double distanceMeters(double aLat, double aLon, double bLat, double bLon) {
  final p = math.pi / 180;
  final dLat = (bLat - aLat) * p;
  final dLon = (bLon - aLon) * p;
  final h =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(aLat * p) *
          math.cos(bLat * p) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  return 6371000 *
      2 *
      math.atan2(
        math.sqrt(h.clamp(0.0, 1.0)),
        math.sqrt((1 - h).clamp(0.0, 1.0)),
      );
}

String localFocus(String goal) {
  final s = goal.toLowerCase();
  if (RegExp(r'garden|park|nature|green|bird|tree').hasMatch(s)) {
    return 'nature';
  }
  if (RegExp(
    r'architect|building|design|monument|structure|sculpture|art|modernist',
  ).hasMatch(s)) {
    return 'architecture';
  }
  if (RegExp(r'community|people|memory|personal|local').hasMatch(s)) {
    return 'community';
  }
  return 'history';
}

String localOrder(String goal) =>
    RegExp(
      r'\b(nearest|closest|short walk|nearby first|by distance)\b',
      caseSensitive: false,
    ).hasMatch(goal)
    ? 'distance'
    : 'relevance';

/// Validate the *structured* model tool call; prose and all other tools are rejected.
Map<String, String> parsePlannerResponse(Map<String, dynamic> response) {
  try {
    final choices = response['choices'] as List;
    final msg = (choices.first as Map)['message'] as Map;
    final calls = msg['tool_calls'] as List;
    if (calls.length != 1) {
      throw const FormatException('Expected exactly one tool call');
    }
    final call = calls.first as Map;
    if (call['type'] != 'function') {
      throw const FormatException('Not a function');
    }
    final fn = call['function'] as Map;
    if (fn['name'] != 'discover_places') {
      throw const FormatException('Tool not allowed');
    }
    final raw = fn['arguments'];
    final Map args = raw is String ? jsonDecode(raw) as Map : raw as Map;
    if (args.keys.any((x) => x != 'focus' && x != 'order')) {
      throw const FormatException('Unexpected argument');
    }
    final focus = args['focus'], order = args['order'];
    if (!const [
          'architecture',
          'history',
          'nature',
          'community',
        ].contains(focus) ||
        !const ['relevance', 'distance'].contains(order)) {
      throw const FormatException('Invalid enum');
    }
    return {'focus': focus as String, 'order': order as String};
  } catch (_) {
    throw const FormatException('Invalid or disallowed planner output');
  }
}

bool validSourceUrl(String url) {
  if (url.length > 500 || RegExp(r'\s').hasMatch(url)) return false;
  final u = Uri.tryParse(url);
  if (u == null ||
      u.scheme != 'https' ||
      u.userInfo.isNotEmpty ||
      !u.host.contains('.') ||
      InternetAddress.tryParse(u.host) != null) {
    return false;
  }
  final host = u.host.toLowerCase();
  if (host.endsWith('.') ||
      host.endsWith('.local') ||
      host.endsWith('.localhost') ||
      host.endsWith('.internal') ||
      host.endsWith('.invalid') ||
      host.endsWith('.test')) {
    return false;
  }
  // This is a syntactic check, not a DNS lookup or an endorsement of the source.
  return RegExp(r'^[a-z0-9](?:[a-z0-9.-]*[a-z0-9])?$').hasMatch(host) &&
      !host.contains('..');
}

/// Validates coordinates and provenance; it does not establish historical truth.
Map<String, dynamic>? checkCandidate(
  Map<String, dynamic> c,
  double lat,
  double lon,
  int radius, {
  bool requireCrosscheck = false,
}) {
  final qid = c['qid'];
  final title = c['title'];
  final desc = c['description'];
  final a = c['latitude'], b = c['longitude'];
  if (qid is! String ||
      !RegExp(r'^Q[1-9][0-9]*$').hasMatch(qid) ||
      title is! String ||
      title.trim().isEmpty ||
      title.length > 200 ||
      desc is! String ||
      desc.trim().length < 4 ||
      desc.length > 300 ||
      a is! num ||
      b is! num ||
      !a.isFinite ||
      !b.isFinite ||
      a < -90 ||
      a > 90 ||
      b < -180 ||
      b > 180) {
    return null;
  }
  if (!const {
    'live',
    'snapshot',
    'wikipedia_only',
  }.contains(c['sourceMode'] ?? 'snapshot')) {
    return null;
  }
  final url = c['source'];
  final wikiOnly = c['sourceMode'] == 'wikipedia_only';
  if (wikiOnly) {
    if (url is! String ||
        !RegExp(r'^https://en\.wikipedia\.org/\?curid=[0-9]+$').hasMatch(url)) {
      return null;
    }
  } else if (url != 'https://www.wikidata.org/wiki/$qid') {
    return null;
  }
  final distance = distanceMeters(lat, lon, a.toDouble(), b.toDouble());
  if (distance > radius) return null;
  double? disagreement;
  if (c['wikiLatitude'] is num && c['wikiLongitude'] is num) {
    final wlat = c['wikiLatitude'] as num, wlon = c['wikiLongitude'] as num;
    if (!wlat.isFinite ||
        !wlon.isFinite ||
        wlat < -90 ||
        wlat > 90 ||
        wlon < -180 ||
        wlon > 180) {
      return null;
    }
    disagreement = distanceMeters(
      a.toDouble(),
      b.toDouble(),
      wlat.toDouble(),
      wlon.toDouble(),
    );
    if (disagreement > 750) return null;
  } else if (requireCrosscheck) {
    return null;
  }
  final years =
      (c['years'] is List ? c['years'] as List : const [])
          .whereType<int>()
          .where((y) => y > 0 && y <= DateTime.now().year)
          .toSet()
          .toList()
        ..sort();
  // Never assert a disputed or undocumented date as fact. Values are attributed.
  final year = years.length == 1 ? years.first : null;
  return {
    'qid': qid,
    'title': title.trim(),
    'description': desc.trim(),
    'latitude': a.toDouble(),
    'longitude': b.toDouble(),
    'source': url,
    'wikiUrl': c['wikiUrl'],
    'distanceMeters': distance.round(),
    'inception': year,
    'conflictingYears': years.length > 1,
    'coordinateCheck': disagreement == null ? 'snapshot_only' : 'compared',
    'coordinateDifferenceMeters': disagreement?.round(),
    'sourceMode': c['sourceMode'] ?? 'snapshot',
    'snapshot': c['snapshot'],
  };
}

int relevanceScore(Map<String, dynamic> place, String focus) {
  final s = '${place['title']} ${place['description']}'.toLowerCase();
  const terms = {
    'architecture': [
      'monument',
      'building',
      'sculpture',
      'architecture',
      'museum',
      'complex',
      'garden',
      'court',
      'palace',
    ],
    'nature': ['garden', 'park', 'bird', 'lake', 'forest', 'nature'],
    'community': [
      'museum',
      'temple',
      'gurdwara',
      'garden',
      'public',
      'memorial',
    ],
    'history': [
      'monument',
      'museum',
      'memorial',
      'fort',
      'temple',
      'gurdwara',
      'historic',
      'complex',
    ],
  };
  return (terms[focus] ?? terms['history']!).where(s.contains).length;
}

List<Map<String, dynamic>> selectCandidates(
  List<Map<String, dynamic>> candidates,
  double lat,
  double lon,
  int radius,
  String focus,
  String order, {
  bool requireCrosscheck = false,
}) {
  final valid = <Map<String, dynamic>>[];
  final seen = <String>{};
  for (final c in candidates) {
    final checked = checkCandidate(
      c,
      lat,
      lon,
      radius,
      requireCrosscheck: requireCrosscheck,
    );
    if (checked != null && seen.add(checked['qid'] as String)) {
      valid.add(checked);
    }
  }
  valid.sort((a, b) {
    if (order == 'relevance') {
      final cmp = relevanceScore(b, focus).compareTo(relevanceScore(a, focus));
      if (cmp != 0) return cmp;
    }
    return (a['distanceMeters'] as int).compareTo(b['distanceMeters'] as int);
  });
  return valid.take(4).toList();
}

String storyText(Map<String, dynamic> place) {
  final publisher = switch (place['sourceMode']) {
    'institutional_live' => 'UNESCO World Heritage Centre',
    'archival_reference' => 'the cited historical reference',
    'wikipedia_only' => 'Wikipedia',
    _ => 'Wikidata',
  };
  return "${place['title']} is described by $publisher as ${place['description']}. "
      'This is a starting point for exploration, not a verified historical account.';
}
