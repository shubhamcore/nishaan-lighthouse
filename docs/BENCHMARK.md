# Evaluation and reproducibility

## Snapshot of executed checks

| Suite | Result | What it actually covers |
|---|---:|---|
| Dart full suite | **104/104** | 103 unit cases, including 42 synthetic policy cases, plus one generated greeting integration test. [Log](evidence/full-test.log) |
| Local API suite | **88/88** | Live local Serverpod/PostgreSQL; includes invalid inputs, access tokens, simulated outage, approval/read-back, private photo/audio storage, moderation, concurrent withdrawal and byte-limited streaming requests. Server used `NISHAAN_TESTING=1`; the limiter was tested separately in unit tests. [Raw results](evidence/api-results.json) |
| Browser suite | **32/32** | Chromium desktop and 390 px mobile; location was emulated, not a physical phone. Includes denial handling, emulated-microphone recording, photo/audio review, XSS rendering and withdrawal. [Raw results](evidence/browser-results.json) |
| Automated accessibility | **0 detected violations** in four states | axe-core WCAG 2/2.1 A/AA tagged checks for desktop initial, desktop approval, desktop voice-note attachment and mobile initial; each has an incomplete/manual-review category. This is **not** a full accessibility certification. [Report](evidence/accessibility-audit.json) |
| Static analysis | **No issues** | `dart analyze --fatal-infos`; [log](evidence/analyze.log). |

These checks overlap, were written by the builders and do not constitute independent real-world trials. Passing tests cannot establish factual correctness, production security, usability or fairness.

## 42-case synthetic policy comparison

The fixture file [`nishaan_server/test/fixtures/supportedness_cases.json`](../nishaan_server/test/fixtures/supportedness_cases.json) defines 42 **single-candidate** cases: 20 labelled supported under this prototype's policy and 22 unsupported. Cases include identifier/source mismatch, HTTP/host tampering, out-of-radius or invalid coordinates, absent/disagreeing second coordinates, conflicting dates, valid boundary coordinates and a labelled single-source Wikipedia fallback.

- **Baseline:** show the first supplied candidate without provenance, coordinate or radius checks.
- **Guarded:** apply the actual `checkCandidate` function to the same candidate and scenario settings.
- **Ground truth:** hand-written policy labels in synthetic fixtures, not adjudicated real history. The case mix was deliberately adversarial and is not an estimate of real-world prevalence.

| Policy-label metric | Naive first-candidate | Nishaan guard |
|---|---:|---:|
| True positives | 20 | 20 |
| True negatives | 0 | 22 |
| False positives | 22 | 0 |
| False negatives | 0 | 0 |
| Agreement / accuracy | **20/42 = 47.6%** | **42/42 = 100%** |
| Precision | 47.6% | 100% |
| Recall | 100% | 100% |

This shows agreement with the chosen synthetic policy, not a 52.4-point improvement in factual accuracy in the world. Both the baseline and fixture construction are simple; the baseline is not a modern competing product. [Per-case data and exact calculation](evidence/supportedness-benchmark.json).

```bash
cd nishaan_server
dart test
dart run tool/benchmark.dart
```

## Observed agent runs

The [recorded local demo](evidence/demo-observation.json) used a real `scaledown/toolcall-fast:free` structured plan, intentionally injected a source outage, recovered to **four sample records**, paused, and after an automated approval read back 4/4 expected source URLs and coordinates. The latest [API suite](evidence/api-results.json) observed a rules-based planner fallback, the same simulated recovery and a four-record read-back. The injected outage occurred **before** a live source request; its network request count was the model request, not a successful Wikimedia call. The [captioned recording](evidence/nishaan-demo.mp4) is the same recorded run described above. Browser clicks in the test/video are automation standing in for a human; the UI requires an explicit approval action.

In a separate live-source run, Wikipedia responded and Wikidata enrichment was unavailable; the result was labelled `wikipedia_only`, without a second-coordinate comparison. Two-source success is covered by mocked HTTP in the unit suite; no successful live two-source run is claimed. Some opt-in model calls timed out and correctly fell back to rules; the recorded combined run's model call succeeded. Provider-reported cost in one successful response was zero; this is not a pricing guarantee.

The snapshot was captured **19 Dec UTC / 20 Dec IST** and contains 15 Wikidata records across four preset city areas. Coverage is finite. The snapshot, simulated failure and simulated arrival are clearly labelled, not presented as live telemetry.

## Failure → fix → retest

- First API pass found a real routing issue: a global SPA fallback turned an API 404 into a 200 HTML page. The SPA fallback was removed in favor of static file routes; unauthorized task detail now returns JSON 404. [First run](evidence/api-first-run.json); [retest](evidence/api-results.json).
- First browser pass timed out because the test expected a transient message that immediately changed to `pending`; the application had submitted correctly. The test now waits for the durable state. [First run](evidence/browser-first-run.json).
- An initial axe scan flagged one rule across **66 low-contrast elements**. The text palette and sizes were revised, and a scrollable mobile region was made keyboard-focusable. The latest four-state automated scan detects zero violations, with manual review still needed. [Before](evidence/accessibility-first-run.json) · [after](evidence/accessibility-audit.json).
- Independent automated critiques flagged missing withdrawal. Owner withdrawal and photo/audio deletion were added and tested; text and transcripts remain in private history. See [reviews](JUDGES.md).

- The first audio browser test caught a real Content Security Policy defect: private voice-note blob URLs could not play. Adding a narrow `media-src 'self' blob:` directive fixed it; [failure](evidence/browser-audio-csp-failure.json) and [retest](evidence/browser-results.json). A simultaneous full test, browser and accessibility run also exhausted the constrained environment's pool/CPU; the suites passed when run separately. [Concurrent failure log](evidence/full-test-concurrent-load-failure.log).

## Re-run integration/browser checks safely

Use a **disposable local database**, with the backend started using `NISHAAN_TESTING=1` and a local `NISHAAN_CURATOR_KEY`; the scripts intentionally write and publish synthetic records. From the project root:

```bash
npm ci && npx playwright install chromium
export NISHAAN_CURATOR_TEST_KEY='same-disposable-key-used-by-test-server'
python3 tools/api_smoke.py
npm run test:browser
npm run test:a11y
```

Do not run against production. Live-provider results and timings may differ. A real-device accessibility/permission test, representative benchmark, load test, security review and human historical validation are still outstanding.
