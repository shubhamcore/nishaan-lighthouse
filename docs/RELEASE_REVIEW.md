# LightHouse submission review

Nishaan now researches an area using a changing, read-only tool menu and returns attributed evidence for review. The local repository and source archive exclude the attachment’s local database, passwords, caches, and private machine state. The supplied code and illustration should be disclosed as prior work and AI-assisted material as applicable. [LightHouse listing and rules](https://unstop.com/hackathons/lighthouse-hackathon-chandigarh-university-cu-ajitgarh-punjab-1809486/amp)

## What changed

| Capability | Evidence in the project |
|---|---|
| Adaptive research | [Agent and source clients](../nishaan_server/lib/src/nishaan/agent.dart) and [policy](../nishaan_server/lib/src/nishaan/research_policy.dart). The live path offers tools based on successful, empty, unavailable and interrupted observations. A task permits eight steps, up to three model decisions, and up to sixteen tool-budget units. Model failure switches the remaining choices to local policy. |
| Durable execution | The existing PostgreSQL task row stores sanitized observations and budget checkpoints. Recovery claims stale rows under a row lock and fences writes with a lease generation. Read-only interrupted work is skipped or safely recomputed. Publication stays under the existing human approval and read-back workflow. The concurrency and write limits are per process. |
| Attributed evidence | [Evidence policy](../nishaan_server/lib/src/nishaan/evidence.dart) compares year assertions and preserves each citation. The [curated Delhi reference](../nishaan_server/data/historical_references.json) captures the ASI inventory’s two attributions and distinguishes construction from inscription or opening. The [UNESCO register](https://data.unesco.org/explore/assets/whc001/) provides an independent institution for listed properties. Wikimedia coordinate agreement is related-source agreement. |
| Community memory | A supplied URL can match a live place citation. A moderator can record a source review and still label the memory itself unverified. Existing consent, private media, moderation and withdrawal remain in the Serverpod route. |
| Release provenance | The deploy workflow stamps the clean Git SHA into the package. The health endpoint checks the migrated task table and reports the package stamp if present. The stamp must be compared with the GitHub checkout and deployment record during rollout. |

## Verified results and limitations

- The [complete Dart suite passed 112/112](evidence/repaired-complete-dart-suite.log), including the migrated PostgreSQL greeting integration, original unit cases, and eight new research tests. The new tests cover observation-driven tools, rejected model permissions, state recovery, a real refused loopback connection, clarification, historical conflict, and UNESCO scoping. Strict Dart analysis and JavaScript syntax passed.
- After the local migration applied, the [original HTTP suite passed 88/88](evidence/repaired-api-results.json) and the [Chromium suite passed 32/32](evidence/repaired-browser-results.json). The browser run covered consent, microphone capture, moderation and withdrawal. A Windows Chromium issue was corrected by capturing with MediaRecorder and converting to the existing WAV format before upload. The [axe report](evidence/repaired-accessibility-audit.json) has zero detected violations across its four states and an incomplete contrast review.
- The [live task traces](evidence/repaired-live-tasks.json) record three real model tool selections in Chandigarh and the curated Delhi construction-date disagreement. Both local tasks published four cards after scripted approval. The archive returned all eight. The [recovery check](evidence/repaired-database-recovery.json) shows the live scanner reclaimed an expired task with a seeded interrupted comparison and restored four results without a new network request.
- [Live upstream preflight](evidence/live-upstream-preflight.json) recorded HTTP 200 from Wikipedia (12 Chandigarh candidates), Wikidata (12 corresponding entities) and the official UNESCO register for Chandigarh, Old Delhi, Agra and Athens. These requests verified connector contracts independently of the application.
- The [paired live benchmark](evidence/repaired-live-benchmark.json) used the [runner](../nishaan_server/tool/live_comparison.dart) with the same four centres and cutoff for the old Wikimedia workflow and the full application. The agent surfaced 3/4 target sites and cited 3/4 correct inscription years, compared with 1/4 targets and 0/4 inscription citations for the baseline. The agent fetched UNESCO records for Agra but its ranking left the Taj Mahal outside the four-card cutoff. Baseline Wikimedia requests met HTTP 429 in two areas, so the comparison combines ranking and source resilience. These four chosen World Heritage areas do not estimate general historical accuracy or performance for unlisted places.
- The [2 minute 35 second local demo](evidence/nishaan-live-research-demo.mp4) shows a live task, visible tool choices, a scoped dispute and scripted approval. The recording uses the local instance and makes no claim about Cloud deployment.
- The Delhi construction disagreement comes from a curated reading of an archival inventory and a tourism profile. It is historical evidence recorded in the bibliography. It does not depend on a live fetch or independently resolve the disputed year. [ASI inventory](https://ignca.gov.in/Asi_data/87960.pdf#page=49) · [Incredible India](https://www.prod.incredibleindia.gov.in/content/incredible-india-v2/en/destinations/delhi/jantar-mantar.html)

## Submission items pending confirmation

- Serverpod Cloud account sign-in, project link, real deployment, migrations and managed storage read-back. Follow the [submission checklist](SUBMISSION.md) and compare `/api/health` with the GitHub checkout SHA after rollout.
- GitHub publication to the chosen account and a signed-out check of the repo URL. Keep credential files and disposable server data outside the commit.
- Device, user and historical expert validation. Use the [field protocol](FIELD_VALIDATION.md). The [three-minute demo plan](DEMO_SCRIPT.md) specifies how to show the actual source, decision path, historical dispute, recovery and publication outcome.
- Submission form and organizer confirmation. The point weights used for internal scoring are supplied by the user. Unstop publishes categories, while the numeric weights in this review are a project assessment.

## Internal rubric

| Category | Score | Basis and deduction |
|---|---:|---|
| Problem and impact | 18/25 | Place-level citations, a real documented disagreement, useful disclosure for community memories, and live upstream coverage across four sites. User outcomes, adoption and expert evaluation are pending. |
| Agentic execution | 23/25 | Three real model choices in one task, bounded branching and fallback, and expired-checkpoint recovery on local PostgreSQL. One target missed the ranking cutoff, and the model is best effort under gateway load. |
| Engineering and safety | 13/15 | Clean analysis, full Dart and HTTP verification, a real refused connection, permission tests, local database migrations and media read-back. Distributed rate controls and Cloud verification remain pending. |
| User experience | 13/15 | Existing responsive brand, map, approval and media flows passed Chromium checks. Card citations, decision labels and uncertainty are visible. Physical-device and assistive-technology evaluations are pending. |
| Originality | 8/10 | Structured provenance and historic disagreement appear beside discovery and community memory. Curated historical coverage currently comprises two sites and the live comparison is narrow. |
| Demo and submission | 7/10 | Recorded live local demo, paired live benchmark and deploy provenance checks. Serverpod Cloud, public repository and submitted links still need verification. |
| Total | **82/100** | Internal evidence-based assessment. |
