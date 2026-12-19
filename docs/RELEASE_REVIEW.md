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

- [111 passing Dart unit tests](evidence/repaired-unit-tests.log) include all 103 original unit tests and eight new research tests. New cases exercise observation-driven tool menus, rejected model permissions, recovery state, a real refused loopback connection, clarification, archival conflict and UNESCO component scoping.
- `dart analyze --fatal-infos` completed with no issues. `node --check` passed for the frontend script. The full Dart run exited while loading the PostgreSQL-backed integration test, before reporting a result for that test. The recorded archive’s integration, API and browser counts do not certify this build.
- The [Chromium fixture check](evidence/repaired-browser-fixture.json) rendered the new disputed-year panel at 390 px and 1280 px, with no page errors or horizontal overflow in either viewport. The check used static site assets and a labelled fixture.
- [Live upstream preflight](evidence/live-upstream-preflight.json) recorded HTTP 200 from Wikipedia (12 Chandigarh candidates), Wikidata (12 corresponding entities) and the official UNESCO register for Chandigarh, Old Delhi, Agra and Athens. These requests verified connector contracts independently of the application.
- [Paired benchmark](../nishaan_server/tool/live_comparison.dart) compares the old Wikimedia discovery plus enrichment and the full application on the same four centres and a four-card cutoff. It records target retrieval, correctly cited UNESCO inscription year, request count and separate latency. Conditions may vary across requests. The four deliberately selected World Heritage areas test institutional coverage. They do not estimate historical accuracy or generalize to unlisted places.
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
| Agentic execution | 20/25 | Multiple constrained tools, observation-dependent branching, refusal and timeout handling, persisted journal, and clarification. The tests demonstrate model-shaped adaptive choices and recovery accounting. A full live agent run and process-crash replay remain unverified for this build. |
| Engineering and safety | 12/15 | Clean analysis and 111 unit passes, actual network refusal, permission boundaries, defensive response limits, and a sanitized source package. The new integration run did not complete, and distributed rate controls and production verification are pending. |
| User experience | 12/15 | Existing responsive brand, map and approval flows preserved in the source, with explicit citation, decision and uncertainty labels. Physical-device and assistive-technology evaluation remain pending. |
| Originality | 8/10 | Structured provenance and historic disagreement appear beside discovery and community memory. Curated historical coverage currently comprises two sites and the live comparison is narrow. |
| Demo and submission | 5/10 | Reproducible three-minute plan, direct upstream evidence, paired benchmark harness and deploy provenance checks. A verified live recording, deployment and submission links are pending. |
| Total | **75/100** | Internal evidence-based assessment. |
