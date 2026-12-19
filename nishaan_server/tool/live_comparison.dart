import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:nishaan_server/src/nishaan/agent.dart';
import 'package:nishaan_server/src/nishaan/domain.dart';
import 'package:nishaan_server/src/nishaan/research_policy.dart';

const cases = [
  ('Chandigarh', 30.75, 76.81, 'capitol complex', '1321', 2016),
  ('Old Delhi', 28.65, 77.24, 'red fort', '231', 2007),
  ('Agra', 27.18, 78.04, 'taj mahal', '252', 1983),
  ('Athens', 37.97, 23.73, 'acropolis', '404', 1987),
];

Future<Record> waitForTask(
  http.Client client,
  Uri base,
  double lat,
  double lon,
  bool useAi,
) async {
  final created = await client
      .post(
        base.resolve('/api/tasks'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'goal':
              'Find architecture and compare founding years and heritage designation',
          'region': 'custom',
          'latitude': lat,
          'longitude': lon,
          'radius': 5000,
          'mode': 'live',
          'useAi': useAi,
          'simulateFailure': false,
        }),
      )
      .timeout(const Duration(seconds: 10));
  if (created.statusCode != 201) {
    throw StateError('Create HTTP ${created.statusCode}');
  }
  final initial = jsonDecode(created.body) as Record;
  final end = DateTime.now().add(const Duration(seconds: 110));
  while (DateTime.now().isBefore(end)) {
    final response = await client
        .get(
          base.resolve('/api/tasks/${initial['taskKey']}'),
          headers: {'X-Task-Token': initial['token'] as String},
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw StateError('Poll HTTP ${response.statusCode}');
    }
    final task = jsonDecode(response.body) as Record;
    if (!const {'queued', 'running'}.contains(task['status'])) return task;
    await Future<void>.delayed(const Duration(milliseconds: 750));
  }
  throw StateError('Task exceeded live comparison deadline');
}

bool found(List<Record> places, String title) =>
    places.any((p) => (p['title'] as String).toLowerCase().contains(title));

bool cited(List<Record> places, String title, String id, int year) =>
    places.any(
      (p) =>
          (p['title'] as String).toLowerCase().contains(title) &&
          (p['claims'] as List? ?? const []).any(
            (c) =>
                c['label'] == 'World Heritage inscription year' &&
                (c['citations'] as List).any(
                  (s) =>
                      (s['url'] == 'https://whc.unesco.org/en/list/$id/' ||
                          s['url'] ==
                              'https://whc.unesco.org/en/list/$id/maps/') &&
                      s['value'] == year,
                ),
          ),
    );

Future<void> main(List<String> args) async {
  final base = Uri.parse(
    Platform.environment['NISHAAN_BASE_URL'] ?? 'http://localhost:8082',
  );
  final client = http.Client();
  final rows = <Record>[];
  try {
    for (final (name, lat, lon, title, id, year) in cases) {
      final budget = ToolBudget();
      final tools = ResearchTools(client, budget);
      final watch = Stopwatch()..start();
      var baseline = <Record>[];
      String? baselineError;
      try {
        final actual = await tools.nearbyFromLive(lat, lon, 5000);
        baseline = selectCandidates(
          actual,
          lat,
          lon,
          5000,
          'architecture',
          'relevance',
          requireCrosscheck:
              actual.isNotEmpty && actual.first['sourceMode'] == 'live',
        );
      } catch (e) {
        baselineError = e is UpstreamFailure
            ? e.message
            : e.runtimeType.toString();
      }
      final baselineMs = watch.elapsedMilliseconds;
      watch.reset();
      final task = await waitForTask(
        client,
        base,
        lat,
        lon,
        args.contains('--ai'),
      );
      final results = (task['results'] as List).cast<Record>();
      final live = results
          .where(
            (p) => const {
              'live',
              'wikipedia_only',
              'institutional_live',
            }.contains(p['sourceMode']),
          )
          .toList();
      final model = task['model'] as Record;
      rows.add({
        'area': name,
        'reference': 'https://whc.unesco.org/en/list/$id/',
        'baseline': {
          'targetInTopFour': found(baseline, title),
          'correctCitedInscription': cited(baseline, title, id, year),
          'titles': baseline.map((p) => p['title']).toList(),
          'error': baselineError,
          'networkRequests': budget.requests,
          'elapsedMs': baselineMs,
        },
        'agent': {
          'status': task['status'],
          'targetInTopFour': found(live, title),
          'correctCitedInscription': cited(live, title, id, year),
          'places': results
              .map(
                (p) => {
                  'title': p['title'],
                  'mode': p['sourceMode'],
                  'claims': p['claims'],
                },
              )
              .toList(),
          'steps': model['steps'],
          'networkRequests': model['networkRequests'],
          'modelToolSelections': model['modelToolSelections'] ?? 0,
          'elapsedMs': watch.elapsedMilliseconds,
        },
      });
      stderr.writeln('Completed $name');
    }
  } finally {
    client.close();
    stdout.writeln(
      const JsonEncoder.withIndent('  ').convert({
        'runAt': DateTime.now().toUtc().toIso8601String(),
        'cases': rows,
      }),
    );
  }
}
