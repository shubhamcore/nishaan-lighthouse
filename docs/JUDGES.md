# Critical reviews — automated, not official judging

Three separate model calls evaluated the same non-personal factual dossier. The calls did not see one another's responses, but **all used one gateway, two models belong to the same family, none inspected a deployed app, and none is a human judge**. This is triangulated critique, not three independent human evaluations. The 25/25/15/15/10/10 rubric was requested for internal review; the official guide did not supply this numeric rubric.

| Reviewer model | Before fixes | After fixes | Maximum |
|---|---:|---:|---:|
| Upstage Solar Mini 4.5 | 59 | 64 | 100 |
| NVIDIA Nemotron Super VL | 54 | 60 | 100 |
| NVIDIA Nemotron Lightning | 50 | 20 | 100 |

Scores are model-generated impressions, **not measured contest scores**. The post-fix Lightning review contains a factual error: it says the prototype lacks sources, consent and a map/location trigger, although those features are present and exercised locally. It also treats a native Flutter UI as necessary; the official guide recommends Flutter but its explicit cross-track mandatory requirements are meaningful Serverpod use and Cloud deployment. This weakens confidence in that model's 20/100, but does not justify discarding its correct concerns about the missing submission artifacts or inventing a higher score. Score differences are not reliable estimates of improvement.

## Shared, well-supported criticisms

1. **Critical blocker:** no Serverpod Cloud deployment, accessible GitHub repo or completed submission. The guide makes the first two mandatory. The team must complete and test these with its own accounts.
2. No users, interviews, real-phone testing, adoption evidence, field evaluation or independent historical review. PostgreSQL read-back checks persistence, not truth.
3. Live Wikipedia-only fallback was demonstrated, but live two-source enrichment was not; AI/source availability varies. The outage in the main demonstration was deliberately injected.
4. The benchmark uses 42 hand-labelled synthetic policy cases and a deliberately simple accept-all baseline. It does not demonstrate real-world factual accuracy.
5. The prototype lacks production identity, distributed abuse controls, a crash-resumable queue, abuse reporting, full retention/deletion and a security audit. The accessibility scan is automated and incomplete.

## Changes after the first review

- Added owner withdrawal of community contributions and photo/audio deletion, with row-lock checks against concurrent moderator approval. Tests cover idempotency and three races; storage-failure injection remains untested. Text and transcripts remain in private task history.
- Added consent-based voice notes with mandatory transcripts and Serverpod private storage. Browser microphone testing used a synthetic device; no real phone was tested.
- Fixed low contrast and keyboard focus issues, added location-denial handling, and reran axe in four states: zero detected violations, one incomplete category each. This is not a full accessibility audit.
- Added byte-limited streaming JSON and tests for chunked oversize bodies, expanded the suite to **104 Dart / 88 API / 32 browser checks**, and recorded a captioned local walkthrough with a real structured model call and simulated outage.
- Cloud/GitHub, users, expert validation and production hardening remain **unresolved**. No 95/100 claim is supported.

## Reproducibility and evidence

[Pre-fix dossier](evidence/judge-dossier.txt) · [Pre-fix raw responses](evidence/judges-raw.json) · [Post-fix dossier](evidence/judge-dossier-postfix.txt) · [Post-fix raw responses](evidence/judges-postfix-raw.json) · [Test evidence](BENCHMARK.md).

`tools/independent_judges.py` performs separate calls to a third-party gateway; providers may retain prompts and model availability can change. Send only material you are permitted to share. Its output is not deterministic and the reviewers have not been validated as a reliable scoring instrument.
