"""Read measured values for the existing Nishaan PDF and slide generators."""

from json import loads
from pathlib import Path
import re
from statistics import median


EVIDENCE = Path(__file__).resolve().parents[1] / 'docs' / 'evidence'


def read(name):
    return loads((EVIDENCE / name).read_text(encoding='utf-8-sig'))


def tests(name):
    data = read(name)
    rows = data.get('checks', data.get('results'))
    return sum(row['pass'] for row in rows), len(rows)


def dart_total():
    text = (EVIDENCE / 'final-dart-suite.log').read_text(encoding='utf-8-sig')
    match = re.search(r'\+(\d+): All tests passed!', text)
    if not match:
        raise ValueError('The final Dart suite has no completed success line')
    return int(match[1])


def benchmark():
    data = read('paired-benchmark.json')
    rows = data['rows']
    if len(rows) != data['planned']:
        raise ValueError('The paired benchmark has incomplete coverage')
    summary = {}
    for arm in ('legacy', 'rules', 'ai'):
        runs = [row['arms'][arm] for row in rows]
        summary[arm] = {
            'goals': sum(run['goalMet'] for run in runs),
            'retrieval': sum(run['retrieval'] for run in runs),
            'supported': sum(run['citationSupport'] is True for run in runs),
            'source_cases': sum(run['citationSupport'] is not None for run in runs),
            'median_ms': round(median(run['elapsedMs'] for run in runs)),
            'choices': sum(run['modelSelections'] for run in runs),
        }
    return len(rows), summary
