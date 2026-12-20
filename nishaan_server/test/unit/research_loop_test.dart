import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

import 'package:nishaan_server/src/nishaan/agent.dart';
import 'package:nishaan_server/src/nishaan/evidence.dart';
import 'package:nishaan_server/src/nishaan/research_policy.dart';

Record call(String tool, [String arguments = '{}']) => {
  'choices': [
    {
      'message': {
        'tool_calls': [
          {
            'type': 'function',
            'function': {'name': tool, 'arguments': arguments},
          },
        ],
      },
    },
  ],
};

Record journal(String tool, [String outcome = 'complete']) => {
  'tool': tool,
  'outcome': outcome,
};

void main() {
  test('designation intent promotes both famous and lesser-known entries', () {
    final crowd = List.generate(
      7,
      (i) => <String, dynamic>{
        'qid': 'Q${100 + i}',
        'title': 'Garden monument $i',
        'description': 'building museum architecture monument palace',
        'latitude': 27.18,
        'longitude': 78.04,
        'years': <int>[],
        'sourceMode': 'wikipedia_only',
        'source': 'https://en.wikipedia.org/?curid=${100 + i}',
      },
    );
    final register = [
      for (final (id, name, year) in [
        ('252', 'Taj Mahal', 1983),
        ('922', 'Rani ki Vav', 2014),
      ])
        {
          'qid': 'U$id',
          'title': name,
          'property': name,
          'designationYear': year,
          'source': 'https://whc.unesco.org/en/list/$id/',
          'sourceMode': 'institutional_live',
          'description': 'World Heritage property',
          'distanceMeters': 300,
          'latitude': 27.181,
          'longitude': 78.04,
        },
    ];
    final cards = comparePlaces(
      ResearchState({
        'focus': 'architecture',
        'goalText':
            'Find architecture and verify its World Heritage designation',
        'nearby': crowd,
        'register': register,
      }),
      27.18,
      78.04,
      5000,
    );
    expect(cards.take(2).map((p) => p['title']).toSet(), {
      'Taj Mahal',
      'Rani ki Vav',
    });
    expect(verifyResearchOutput(cards, 27.18, 78.04, 5000), hasLength(4));
    expect(
      verifyResearchOutput(
        [
          {...cards.first, 'source': 'https://127.0.0.1'},
        ],
        27.18,
        78.04,
        5000,
      ),
      isEmpty,
    );
  });

  test(
    'account tool accepts only a short distinct list of observed place IDs',
    () {
      final valid = parseResearchAction(
        call('read_accounts', '{"place_ids":["Q2"]}'),
        ['read_accounts'],
        ['Q1', 'Q2'],
      );
      expect(valid.placeIds, ['Q2']);
      for (final invalid in [
        '{"place_ids":["Q9"]}',
        '{"place_ids":["Q1","Q1"]}',
        '{"place_ids":["Q1"],"url":"https://example.invalid"}',
      ]) {
        expect(
          () => parseResearchAction(
            call('read_accounts', invalid),
            ['read_accounts'],
            ['Q1'],
          ),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'archival disagreement stays separate from live discovery and inauguration',
    () {
      final references =
          (jsonDecode(
                    File(
                      'assets/data/historical_references.json',
                    ).readAsStringSync(),
                  )
                  as List)
              .cast<Record>();
      final state = ResearchState({
        'focus': 'history',
        'compareDates': true,
        'references': references,
      });
      final card = comparePlaces(state, 28.63, 77.22, 2000).single;
      expect(card['sourceMode'], 'archival_reference');
      expect(card['conflictingYears'], isTrue);
      expect(card['inception'], isNull);
      final claim = (card['claims'] as List).single as Map;
      expect(claim['label'], 'Construction year');
      expect(claim['retrieval'], 'curated_reference');
      expect((claim['citations'] as List).map((s) => s['value']).toSet(), {
        1710,
        1724,
      });
      expect(
        communityContextMatches(
          card,
          'https://ignca.gov.in/Asi_data/87960.pdf#page=49',
        ),
        isFalse,
      );
    },
  );

  test('model receives a different menu after a source fails', () async {
    final state = ResearchState({'focus': 'history'});
    final chosen = ['discover_nearby', 'check_register'];
    var turn = 0;
    final client = MockClient((request) async {
      final payload = jsonDecode(request.body) as Record;
      final observation =
          jsonDecode(payload['messages'].last['content'] as String) as Record;
      final menu = (payload['tools'] as List).map((t) => t['function']['name']);
      if (turn == 0) {
        expect(menu, containsAll(chosen));
      } else {
        expect(menu, isNot(contains('discover_nearby')));
        expect(menu, isNot(contains('expand_nearby')));
        expect(observation['observations'][0]['outcome'], 'unavailable');
      }
      return http.Response(jsonEncode(call(chosen[turn++])), 200);
    });
    addTearDown(client.close);
    final tools = ResearchTools(client, ToolBudget());
    expect(
      await tools.chooseAction('Compare dates', state, state.available('live')),
      'discover_nearby',
    );
    state.steps.add(journal('discover_nearby', 'unavailable'));
    expect(
      await tools.chooseAction('Compare dates', state, state.available('live')),
      'check_register',
    );
    state.steps.add(journal('check_register'));
    expect(state.selectLocally(state.available('live')), 'read_snapshot');
  });

  test('a model cannot add a URL or reach publication or a disabled tool', () {
    expect(
      () => parseResearchCall(call('finish_research'), ['discover_nearby']),
      throwsFormatException,
    );
    expect(
      () => parseResearchCall(call('publish'), ['discover_nearby']),
      throwsFormatException,
    );
    expect(
      () => parseResearchCall(
        call('discover_nearby', '{"url":"https://example.com"}'),
        ['discover_nearby'],
      ),
      throwsFormatException,
    );
  });

  test(
    'recovery retains completed data and accounts for interrupted network work',
    () {
      final original = ResearchState({
        'focus': 'history',
        'pendingModel': true,
        'steps': [
          journal('discover_nearby'),
          journal('lookup_records', 'started'),
        ],
        'nearby': [
          {'qid': 'Q1'},
        ],
      });
      final restored = ResearchState(
        jsonDecode(jsonEncode(original.data)) as Record,
      );
      expect(restored.recoverBudget(14), 11);
      expect(restored.records('nearby').single['qid'], 'Q1');
      expect(restored.steps.last['outcome'], 'interrupted');
      expect(restored.available('live'), isNot(contains('lookup_records')));
      expect(restored.data['requestCountIncomplete'], isTrue);
      expect(restored.recoverBudget(11), 11);
      final now = DateTime.utc(2026, 12, 20);
      expect(canClaimResearch('running', now, now, recovering: true), isFalse);
      expect(
        canClaimResearch(
          'running',
          now.subtract(const Duration(seconds: 91)),
          now,
          recovering: true,
        ),
        isTrue,
      );
      expect(
        canClaimResearch(
          'completed',
          now.subtract(const Duration(days: 1)),
          now,
          recovering: true,
        ),
        isFalse,
      );
    },
  );

  test(
    'unknown locations end with a clarification after evidence comparison',
    () {
      final state = ResearchState({'focus': 'history'});
      for (final tool in [
        'discover_nearby',
        'expand_nearby',
        'check_register',
        'read_snapshot',
        'compare_evidence',
      ]) {
        expect(state.available('live'), contains(tool));
        state.steps.add(journal(tool));
      }
      expect(state.available('live'), ['request_clarification']);
    },
  );

  test(
    'an actual refused TCP connection is retried once, then becomes unavailable',
    () async {
      final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final address = Uri.parse('http://127.0.0.1:${socket.port}/');
      await socket.close();
      final client = http.Client();
      addTearDown(client.close);
      final upstream = MockClient((_) => client.get(address));
      addTearDown(upstream.close);
      final budget = ToolBudget();
      await expectLater(
        ResearchTools(upstream, budget).discoverNearby(0, 0, 500),
        throwsA(isA<UpstreamFailure>()),
      );
      expect(budget.requests, 2);
    },
  );

  test(
    'different years retain citations and a contested account has no chosen date',
    () {
      final places = comparePlaces(
        ResearchState({
          'focus': 'history',
          'records': [
            {
              'qid': 'Q1',
              'title': 'Test museum',
              'description': 'Local history museum',
              'latitude': 30.75,
              'longitude': 76.81,
              'wikiLatitude': 30.75,
              'wikiLongitude': 76.81,
              'years': [1950],
              'sourceMode': 'live',
              'source': 'https://www.wikidata.org/wiki/Q1',
              'wikiUrl': 'https://en.wikipedia.org/?curid=21',
            },
          ],
          'accounts': [
            {
              'qid': 'Q1',
              'years': [1952],
            },
          ],
        }),
        30.75,
        76.81,
        5000,
      );
      expect(places.single['inception'], isNull);
      expect(places.single['conflictingYears'], isTrue);
      final claim = (places.single['claims'] as List).last as Map;
      expect(claim['status'], 'conflicting');
      expect((claim['citations'] as List).map((c) => c['value']), [1950, 1952]);
      expect(
        articleInception(
          'Test museum',
          'Test museum was built in 1950. It opened in 1952.',
        ),
        isEmpty,
      );
      expect(
        articleInception('Test museum', 'Test museum was founded in 1950.'),
        [1950],
      );
      expect(
        communityContextMatches(
          places.single,
          'https://en.wikipedia.org/?curid=21#History',
        ),
        isTrue,
      );
      expect(
        communityContextMatches(
          places.single,
          'https://en.wikipedia.org/?curid=22',
        ),
        isFalse,
      );
    },
  );

  test(
    'UNESCO uses local component coordinates and scopes inscription separately',
    () {
      final records = parseRegister(
        [
          {
            'id_no': '1321',
            'name_en': 'The Architectural Work of Le Corbusier',
            'date_inscribed': '2016',
            'components_list': jsonEncode([
              {
                'ref': '1321rev-014',
                'name': 'Complexe du Capitole',
                'latitude': 30.7575,
                'longitude': 76.80556,
              },
              {
                'ref': '1321-002',
                'name': 'Distant component',
                'latitude': 45.7,
                'longitude': 4.8,
              },
            ]),
          },
        ],
        30.75,
        76.81,
        5000,
      );
      final results = comparePlaces(
        ResearchState({'focus': 'architecture', 'register': records}),
        30.75,
        76.81,
        5000,
      );
      expect(results.single['title'], 'Capitol Complex');
      expect(results.single['sourceMode'], 'institutional_live');
      final inscription = (results.single['claims'] as List).single as Map;
      expect(inscription['label'], 'World Heritage inscription year');
      expect(inscription['scope'], 'The Architectural Work of Le Corbusier');
      expect(inscription['citations'].single['value'], 2016);
    },
  );
}
