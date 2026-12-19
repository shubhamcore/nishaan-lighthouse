# Architecture, workflow and safeguards

![Architecture diagram](architecture.svg)

[Open the standalone workflow diagram](workflow.svg).

```mermaid
flowchart LR
  P[Person / browser] -->|goal, consent, rounded search centre| API[Serverpod web + JSON routes]
  P -->|opt-in device proximity stays local| GEO[Browser geolocation]
  API --> DB[(PostgreSQL tasks, events, stories)]
  API --> A[Bounded discovery worker]
  A -->|optional structured call| LLM[Configured AI gateway]
  A -->|allowlisted HTTPS| W[Wikipedia + Wikidata]
  A --> S[Labelled local snapshot]
  A -->|review required| P
  P -->|approve| API
  API -->|write then separate read-back| DB
  P -->|consented photo / audio + story| API
  API --> F[(Private Serverpod storage)]
  C[Moderator with operator key] --> API
  API -->|approved only| PUB[Shared archive and map]
```

## Agent state machine

```mermaid
stateDiagram-v2
  [*] --> queued: validated request
  queued --> running: process-local worker slot
  running --> awaiting_approval: supported candidates found
  running --> no_results: no supported candidates
  running --> failed: unexpected error
  awaiting_approval --> completed: explicit approval + write + read-back
  awaiting_approval --> awaiting_approval: no approval
```

The worker first uses a local goal classifier or, with explicit opt-in, accepts exactly one model `discover_places` function call with allowlisted `focus` and `order` enums. External content is data, not an instruction. The code—not the model—constructs source URLs, checks candidates, ranks up to four and determines transitions. A 12-unit task budget, eight-second source timeouts, one retry on timeout/connection error and no immediate retry on HTTP 429/503 bound work. A process-local maximum of three workers bounds simultaneous source requests per process; this is **not** a distributed limiter.

Successful Wikipedia + Wikidata enrichment compares coordinates (rejecting disagreement over 750 m); a current Wikidata `maxlag`/failure can yield explicitly labelled Wikipedia-only metadata without a second coordinate, or an explicitly labelled snapshot when discovery fails. No result is invented to fill an empty area. Structured source checks are not independent historical verification.

Approval writes deterministic story keys in a transaction, then performs a separate database read to compare saved source URLs and coordinates. It confirms persistence only. Community publication requires consent and a separate moderator action. Photo bytes are size/dimension limited, JPEG-decoded and re-encoded without EXIF. Optional 10-second voice notes are normalized to mono 8 kHz PCM WAV with non-audio chunks discarded and a user-supplied transcript required. Both are stored in **private** Serverpod storage, read back, and served publicly only after approval. Removing container metadata does not anonymise spoken words. Withdrawal is owner-token-protected: it changes the record state under a row lock, hides it publicly and deletes photo and audio files; text and transcripts remain in the task's private history. A withdrawn record cannot be republished by the moderator endpoint. On a storage deletion failure the record stays withdrawn and the owner can retry media removal; injected storage failures have not been tested.

## Data and permission boundaries

- Manually supplied search centres are rounded to two decimals before storage and live search. Presets are approximate. A browser proximity watch is opt-in, stays in the browser and can be stopped; actual maps/source providers may receive IP address and requested map/search area.
- Goals and approximate centres are stored with the task. The model receives the goal only when the user selects AI planning. The default free provider and its upstream models may log/use prompts. Never enter secrets or personal data.
- Per-task access uses a random bearer token kept in the browser tab's `sessionStorage`; the server stores a digest. Lost tokens are not recoverable. Moderator access uses a server-configured key. Neither is a replacement for production account identity, authorization, key management or an independent security audit.
- Community source URLs are syntactically checked and rendered as links; they are **not fetched or verified**. User and source text is escaped before HTML rendering. Image filenames and storage paths are server-generated.
- `NISHAAN_TESTING=1` disables the local write limiter for disposable tests. It must be unset in any public environment. Forwarded IP headers are not trusted by the limiter; behind a reverse proxy, users may share one bucket. Use an authenticated edge/shared limiter for production.
- No task retention schedule, full account/data deletion, report-abuse workflow, distributed queue, crash resumption, monitoring/alerting, backup/restore test or full threat model is implemented. A worker interrupted by process termination may leave a task queued/running. Community withdrawal is **not** complete erasure.

## Deployment reality

The running Arena preview is a local Serverpod process with embedded PostgreSQL, not Serverpod Cloud. The scaffold registers Serverpod Cloud storage providers, with database fallback locally; actual Cloud deployment, storage, database settings and migration behavior have **not** been tested here. `Dockerfile` includes the snapshot and the root `.dockerignore` excludes local secrets/database, but Docker was unavailable for a container build test. See [official Cloud launch](https://docs.serverpod.dev/cloud/getting-started/launch) and [submission checklist](SUBMISSION.md).

## Code map

- `lib/src/nishaan/domain.dart`: input validation, model-tool validation, geographic/provenance policy and ranking.
- `lib/src/nishaan/agent.dart`: model and source adapters, bounded worker, events and fallbacks.
- `lib/src/nishaan/routes.dart`: streaming byte-limited JSON, token access, task APIs, approval/read-back, photo/audio normalization, moderation and withdrawal.
- `lib/src/nishaan/*.spy.yaml`, `migrations/`: generated server-only database models and schema migrations.
- `web/site/`: locally bundled responsive interface, Leaflet, fonts and conceptual hero artwork.
- `test/unit/`, `tool/benchmark.dart`, `tools/`: reproducible synthetic/unit, API, browser and automated accessibility tests.
