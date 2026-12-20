# LightHouse release review

## Verified changes

| Area | Evidence |
|---|---|
| Agent decisions | The year-scored, 32-scenario replay accepted 32 of 47 model attempts and used contextual place IDs in seven account calls. The first full run accepted 57 of 60 attempts. Tool ordering differed in 12 cases in the year-scored run. |
| Outcome comparison | Legacy met 5/32 goals. Deterministic and AI-enabled each met 25/32. Each passed all three Agra goals, including the general designation query. Zero AI-only goal wins were observed. |
| Ranking and verification | General named-place and institutional intent signals, structural evidence audit before review, and separate PostgreSQL read-back after approval. Famous and lesser-known ranking regressions and contextual argument tests are in the Dart suite. |
| Institutional evidence | Live UNESCO register plus four curated reference records. Sanchi and Konârak use institutional descriptions with event scope. Curated claims retain their label alongside live evidence. |
| Durability and permissions | PostgreSQL checkpoint recovery, constrained network hosts, owner approval, moderator-only pending-media review and owner withdrawal. Distributed limits, retention, backup drills and independent security audit remain open. |
| Cloud pilot | Serverpod Cloud HTTPS, migrated PostgreSQL, matching public commit, live source retrieval, consented approval, persisted results, managed private photo/audio storage and owner withdrawal passed. The release archive carries the post-rollout receipt. |
| Local QA | 114/114 Dart tests, 88/88 HTTP checks and 32/32 Chromium checks. The accessibility report covers four automated states. Chromium location and microphone use emulated devices. |

[Dart test log](evidence/final-dart-suite.log) · [HTTP report](evidence/final-api-results.json) · [Browser report](evidence/final-browser-results.json) · [Accessibility report](evidence/final-accessibility-audit.json) · [Benchmark method and reference data](BENCHMARK.md) · [Demo](DEMO_SCRIPT.md)

## Requested rubric

| Category | Score | Evidence and limit |
|---|---:|---|
| Agentic AI | 21/25 | Models made measured contextual choices while retaining permissions, recovery and clarification. Both revised arms met 25/32 goals. Incremental task-quality benefit from the model remains unestablished. |
| Technical depth | 23/25 | Passing local integration, browser, fault handling, audit, bounded source replay and database/storage checks. Production smoke verification passed. Distributed controls remain open. |
| Innovation | 13/15 | Scoped institutional and archival claims, cited disputes, transparent decisions and reviewer-controlled community memory. Independent novelty and effectiveness studies are pending. |
| Real-world impact | 9/15 | Institutional evidence and varied locations were exercised. People, physical devices and independent historical reviewers are still needed. |
| UX | 9/10 | The responsive interface retained evidence and consent flows, with Chromium and axe coverage. Manual accessibility and physical mobile checks are pending. |
| Presentation | 9/10 | Synchronized release evidence, source, diagrams, slides, report and reproducible demo. Cloud and GitHub are public. Organizer submission remains pending. |
| **Total** | **84/100** | Internal assessment using the requested category weights. |

## Release gates

1. **Cloud release.** The `nishaan` pilot passed HTTPS, migrated PostgreSQL, release SHA, private storage, live sources, approval and withdrawal checks. Reproduce with the [Cloud smoke procedure](SUBMISSION.md). The public [health route](https://nishaan.serverpod.space/api/health) reports the running stamp when present.
2. **Human studies.** Execute the [Android, iPhone and independent claim-review protocol](FIELD_VALIDATION.md). Report consented results with identifying data withheld.
3. **Submission.** Verify public and deployed links, complete registration requirements, submit the official form, and retain its confirmation.
