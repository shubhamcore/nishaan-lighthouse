// Reproducible synthetic supportedness benchmark.
// Run from nishaan_server: dart run tool/benchmark.dart
import 'dart:convert';
import 'dart:io';
import 'package:nishaan_server/src/nishaan/domain.dart';

Map<String, dynamic> metrics(List<Map<String, dynamic>> rows, String key) {
  var tp = 0, tn = 0, fp = 0, fn = 0;
  for (final r in rows) {
    final actual = r[key] as bool, expected = r['expectedSupported'] as bool;
    if (actual && expected) {
      tp++;
    } else if (!actual && !expected) {
      tn++;
    } else if (actual) {
      fp++;
    } else {
      fn++;
    }
  }
  return {
    'tp': tp,
    'tn': tn,
    'fp': fp,
    'fn': fn,
    'accuracy': (tp + tn) / rows.length,
    'precision': tp + fp == 0 ? null : tp / (tp + fp),
    'recall': tp + fn == 0 ? null : tp / (tp + fn),
  };
}

void main(List<String> args) {
  final file = File('test/fixtures/supportedness_cases.json');
  final fixture = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final base = Map<String, dynamic>.from(fixture['baseCandidate'] as Map);
  final rows = <Map<String, dynamic>>[];
  for (final raw in fixture['scenarios'] as List) {
    final c = Map<String, dynamic>.from(raw as Map);
    final candidate = {
      ...base,
      ...Map<String, dynamic>.from(c['patch'] as Map),
    };
    final center = Map<String, dynamic>.from(
      (c['center'] ?? fixture['center']) as Map,
    );
    final lat = (center['latitude'] as num).toDouble(),
        lon = (center['longitude'] as num).toDouble();
    final requireCrosscheck = c['requireCrosscheck'] == true;
    // Baseline = show the first retrieved candidate without checks. Same input.
    const baseline = true;
    final guarded =
        checkCandidate(
          candidate,
          lat,
          lon,
          fixture['radiusMeters'] as int,
          requireCrosscheck: requireCrosscheck,
        ) !=
        null;
    rows.add({
      'id': c['id'],
      'label': c['label'],
      'expectedSupported': c['expectedSupported'],
      'baselineAccepted': baseline,
      'guardedAccepted': guarded,
    });
  }
  final output = {
    'runUtc': DateTime.now().toUtc().toIso8601String(),
    'dataset':
        '42 synthetic single-candidate policy cases, 20 supported and 22 unsupported; not a representative sample.',
    'metricScope':
        'Acceptance against predefined policy labels; not historical factual accuracy.',
    'baselineDefinition':
        'Return the first candidate without provenance, coordinate or radius checks.',
    'guardDefinition':
        'Run Nishaan checkCandidate against the same synthetic candidate and scenario settings.',
    'n': rows.length,
    'baseline': metrics(rows, 'baselineAccepted'),
    'guarded': metrics(rows, 'guardedAccepted'),
    'scenarios': rows,
  };
  final dest = File(
    args.isEmpty ? '../docs/evidence/supportedness-benchmark.json' : args.first,
  );
  dest.parent.createSync(recursive: true);
  dest.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(output));
  stdout.writeln(
    'Synthetic supportedness benchmark (${rows.length} scenarios)',
  );
  stdout.writeln('Baseline: ${output['baseline']}');
  stdout.writeln('Guarded: ${output['guarded']}');
  if (rows.any((r) => r['guardedAccepted'] != r['expectedSupported'])) {
    exitCode = 1;
  }
}
