# Nishaan

**Source-aware fieldnotes for places hiding in plain sight.** A user starts a bounded research task; the agent plans, looks for nearby places, checks provenance and coordinates, adapts to failures, then asks a person before saving public cards. Community text, photos and optional voice notes wait for moderation.

> **Submission status:** locally verified with 112 Dart tests, 88 HTTP checks and 32 Chromium checks. Serverpod Cloud deployment, a GitHub URL, and real-device, user and expert validation are pending. [Release review](docs/RELEASE_REVIEW.md) · [Live demo](docs/evidence/nishaan-live-research-demo.mp4)

![Nishaan desktop screenshot](docs/evidence/desktop-home.png)

## What actually works

- Serverpod 4.2.0 serves the responsive HTML/JS interface and JSON API, runs bounded workers, and stores tasks, events and story records in PostgreSQL. Photos and voice notes use Serverpod **private** storage, with database storage as the local fallback.
- The live agent chooses from a changing read-only tool menu, using its prior observations to look up records, read historical accounts, check the UNESCO register, compare claims, or ask for better location detail. With AI consent it can make up to three structured model decisions. If the provider fails, local policy continues from existing evidence. Both paths enforce tool and request budgets, allowed hosts, and human approval.
- The timeline and completed observations are checkpointed in PostgreSQL. After a restart a worker can reclaim stale tasks using row locks and a fenced lease. Approved cards show claim-level citations and preserve conflicting founding-year accounts. Wikipedia and Wikidata are treated as related sources. UNESCO inscriptions are scoped to the property and are independent of the Wikimedia evidence.
- Community submissions flag links that match the researched place. A curator can attest they checked a link and still publish the contribution as a memory whose account remains unverified.
- Human approval precedes publication; the server independently reads saved records back and compares their source URLs and coordinates. This verifies persistence, **not the truth of the claims**.
- Opt-in browser proximity shows a banner within 200 m; browser speech synthesis reads a card on request. A separate button clearly marks a **simulated** arrival. Device location is not sent to the server.
- Community submissions require consent and a source URL. Photos are re-encoded without JPEG metadata. Voice notes can be recorded or attached as mono 8 kHz 16-bit PCM WAV, up to 10 seconds, with a contributor-supplied transcript; non-audio WAV chunks are stripped. Both media types are private until moderation. The owner can withdraw a contribution and delete both files; text and transcript remain in private task history. Audio content itself is not anonymised.

## Evidence, not a claim of universal accuracy

| Prior archive evidence | Result | Scope |
|---|---:|---|
| Full Dart suite | **104/104** | 103 project unit cases plus 1 scaffold greeting integration test |
| Local HTTP integration | **88/88** | Includes model/source fallback, streaming body limits, approval, moderation, audio/photo storage and withdrawal; test-mode server |
| Browser checks | **32/32** | Chromium desktop/mobile, emulated location, no real phone |
| Synthetic policy benchmark | **42/42** guarded vs **20/42** naive baseline | Hand-labelled 20 supported / 22 unsupported fixtures; not factual accuracy or representative performance |
| Automated axe checks | **0 detected violations** in four states | Automated WCAG-tagged checks only; manual review remains |

The table describes the supplied archive. See [current verification](docs/RELEASE_REVIEW.md) for the repaired build. The [earlier 71-second recording](docs/evidence/nishaan-demo.mp4) shows a one-call planner and a simulated outage. Use the [current three-minute demo plan](docs/DEMO_SCRIPT.md) for the multi-tool workflow.

## Run locally

Prerequisites: Flutter **3.50.3** (includes Dart 3.14.3; this is the tested toolchain), Serverpod CLI **4.2.0**, an internet connection for first dependency/embedded PostgreSQL downloads, and a modern browser. Local embedded PostgreSQL is configured; do not run a separate database on the same configured port.

The repaired source also resolves with standalone Dart **3.14.4**. For the HTML frontend and server you can use `dart pub get --enforce-lockfile` from the project root. The clean checkout already includes the generated Serverpod protocol and migrations.

```bash
# From this project root, after installing Flutter and Serverpod:
flutter pub get
cp nishaan_server/config/passwords.example.yaml nishaan_server/config/passwords.yaml
# Edit the ignored passwords.yaml locally: replace every placeholder.
cd nishaan_server
serverpod generate
# Optional: set NISHAAN_USER_AGENT to identify your app and a real operator contact.
# Optional: set a long, random NISHAAN_CURATOR_KEY in your local environment.
dart run bin/main.dart --apply-migrations
```

Open **http://localhost:8082**. Click **Try the sample** for the local sample flow. Keep sample and simulation off to run live research. **Use live AI research** opts into the configured provider. The moderator panel requires `NISHAAN_CURATOR_KEY`.

The sample snapshot was captured **19 Dec 2026 UTC / 20 Dec 2026 IST**. It is finite, not an offline app or a complete local history. Live Wikimedia and model services require network access. Configure an identifying `NISHAAN_USER_AGENT` with a real contact before public use, per Wikimedia etiquette.

### Configuration

| Variable | Purpose |
|---|---|
| `NISHAAN_CURATOR_KEY` | Moderator key; at least 24 characters. Keep it private and rotate it outside the app. |
| `NISHAAN_USER_AGENT` | Operator-identifying Wikimedia User-Agent with contact. |
| `NISHAAN_AI_BASE` | Optional HTTPS OpenAI-compatible API base; default is Kilo Gateway. Operator-controlled, never user/model-controlled. |
| `NISHAAN_AI_MODEL` | Optional model name; default `scaledown/toolcall-fast:free`. |
| `NISHAAN_AI_KEY` | Optional server-side gateway credential. Never put it in the browser or repository. |
| `NISHAAN_TESTING=1` | **Disposable local tests only:** disables the process-local write limiter. Never use in a public deployment. |

The default free gateway is best effort and may log or use prompts. AI planning is opt-in; do not enter personal or confidential information. Provider availability, pricing and policies can change.

## Reproduce checks

```bash
cd nishaan_server
dart analyze --fatal-infos
dart test
dart run tool/benchmark.dart
dart run tool/live_comparison.dart
```

For HTTP and browser checks, run a **separate disposable** server with `NISHAAN_TESTING=1` and a local test curator key, then from the repository root:

```bash
npm ci
npx playwright install chromium
export NISHAAN_CURATOR_TEST_KEY='your-disposable-local-test-key'
# Set the same value as NISHAAN_CURATOR_KEY on the disposable server.
python3 tools/api_smoke.py
npm run test:browser
npm run test:a11y
```

These checks create, publish and withdraw explicitly synthetic records. The live AI and Wikimedia steps contact third parties; the scripts report actual success or fallback. Do not run them against a production database. See [benchmark methodology](docs/BENCHMARK.md).

## Architecture and submission

[Architecture & operations](docs/ARCHITECTURE.md) · [Track research & competitors](docs/RESEARCH.md) · [Critical reviews](docs/JUDGES.md) · [3-minute demo script](docs/DEMO_SCRIPT.md) · [30 judge questions](docs/JUDGE_QA.md) · [Final status report](docs/PROJECT_REPORT.md) · [Report PDF](docs/Nishaan_Project_Report.pdf) · [Pitch deck](docs/Nishaan_Pitch_Deck.pptx)

Before submitting, the team must authenticate to Serverpod Cloud and GitHub outside this workspace, deploy and test the Cloud app, push this repository, confirm organizer deadlines, and enter real links/team details in the official submission form. See [submission checklist](docs/SUBMISSION.md). No credentials, public repository or Cloud project were available here.

## Data, privacy and licences

Task goals and approximate search centres are stored on the server; manually entered coordinates are rounded to two decimals. Optional AI sends the goal to the configured gateway; live search sends the search centre to Wikimedia; map tiles contact OpenStreetMap. Session tokens are stored in the current browser tab's `sessionStorage`; losing the token means losing access to that task. There is no full deletion/retention policy or production-grade identity system. See [security and limitations](docs/ARCHITECTURE.md).

Original project code is offered under [MIT](LICENSE); third-party software and data have their own licences. Wikidata data is CC0; Wikipedia text is attributed and linked to its CC BY-SA terms; map tiles © OpenStreetMap contributors. The hero image is an AI-generated conceptual illustration, not a photograph of a real place. See [NOTICE](NOTICE.md).
