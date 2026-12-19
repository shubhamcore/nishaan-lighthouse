# Nishaan — project and delivery report

**Date:** 20 December 2026 (IST) · **Track:** 03, Hidden in Plain Sight · **Status:** local prototype; mandatory deployment and submission incomplete.

## Executive summary

Nishaan is a responsive, source-aware heritage discovery prototype. A person asks it to explore an approximate place; an optional real AI model chooses a constrained read-only discovery plan; Serverpod runs Wikimedia tools and policy checks; the interface shows the event trail, uncertainty and bounded recovery; and a person explicitly approves before records are shared. Approved records are independently read back from PostgreSQL. Contributors can submit consented photos and short voice notes for moderation and can later withdraw them from public view.

The best demonstrated loop uses a **real** structured model call and an **intentionally simulated** source failure. It recovers to four **sample** records and reports 4/4 saved/read-back. A separate live source run returned **Wikipedia-only** results because Wikidata enrichment failed. A later model call timed out and fell back to rules. The recording uses automated browser clicks and a synthetic photo/tone. No live two-source success, real-phone field test, human historical verification or user impact is claimed.

## Acceptance matrix

| Requirement | Evidence/status |
|---|---|
| Official research, track and competitors | Done as desk research; [sources and comparison](RESEARCH.md). No invented interviews or winning claims. |
| Functional full stack | Local Serverpod 4.2, PostgreSQL, HTML/CSS/JS and Leaflet; working API, responsive UI, media and migrations. **Not native Flutter.** |
| Agent, real model and tools | Optional real structured planning call; allowlisted live Wikimedia tools, local policy checks, visible events and bounded fallback. User-started, not always-on. |
| Detection, adaptation and measurable outcome | User goal or opt-in local proximity; recorded simulated outage, recovery, explicit approval and 4/4 persistence read-back. No independent historical truth verification. |
| Human approval, permissions, memory | Per-task owner approval, moderator approval, persisted task/events; process-local limits. No account recovery or crash-resumable queue. |
| Photos/audio and withdrawal | Private storage; photo JPEG normalization, up-to-10-second WAV with transcript, moderator preview; owner withdrawal and media deletion. Storage-failure injection and real-phone use untested; text/transcript retained. |
| Testing and baseline | 104/104 Dart, 88/88 API, 32/32 Chromium; 42 synthetic policy cases vs a naive accept-all baseline. Results overlap and are not representative. [Details](BENCHMARK.md). |
| Accessibility | Zero axe-detected violations in four states; one incomplete category per state. No complete accessibility audit. |
| Three critical judges | Three separate **AI** model calls on a shared dossier, not human judges. Pre-fix 59/54/50; post-fix 64/60/20, with an identified factual error in the last review. [Method and raw responses](JUDGES.md). |
| Artifacts | Local source, architecture/workflow diagrams, benchmark, research, pitch deck, 30 Q&As, demo script and captioned recording. |
| Mandatory Cloud and GitHub | **Blocked / not done.** No Serverpod Cloud account or connected GitHub repository was available; the Arena preview is not Cloud. |
| Final submission | **Not submitted.** Participant names, registration, form completion and submission confirmation are unknown. |

## Measured results and limits

The 42-case comparison uses 20 policy-supported and 22 unsupported synthetic candidates. The naive baseline accepts every candidate: 20 true positives, 22 false positives, 47.6% agreement. The guard matches the hand-designed policy labels on all 42: 20 true positives, 22 true negatives. These labels and cases were written for the validator; **100% here is not a claim about real-world accuracy or historical truth**.

Axe-core's zero detected violations apply only to the four scanned Chromium states. One check per state requires manual attention. A recorded content-security-policy defect blocking audio was fixed, as was an earlier API fallback masking 404s. A concurrent execution of heavyweight test suites exceeded the sandbox's resources; the suites passed when run separately. Full raw evidence and failures are retained.

## Priority next actions

1. **Eligibility:** the account holder must authenticate to Serverpod Cloud and GitHub, deploy, test an actual Cloud URL, publish an accessible repository, verify registration and submit the official form. Follow [SUBMISSION.md](SUBMISSION.md); no secrets in chat.
2. **Truth and user value:** commission independent expert source review and consented local field testing; compare representative examples against a stronger baseline.
3. **Real devices and accessibility:** test actual Android/iOS microphone and location permission flows, low connectivity, keyboard and screen readers.
4. **Production hardening:** authenticated identity and recovery, abuse reporting, full retention/deletion, distributed throttles and durable queues, storage-failure recovery tests, observability, key rotation, backups and independent security review.

No supported evidence establishes 95% completion or a 95/100 contest score. The strongest current conclusion is **a tested local prototype with significant unverified deployment and validation requirements**.
