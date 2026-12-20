# Nishaan project report

Nishaan is a Serverpod heritage research agent that makes site identity, citation scope and uncertainty visible. A person chooses an area and goal, reviews the resulting cards and authorizes publication. Community contributions use a separate moderation flow with private media and owner withdrawal.

## Implementation

The live worker can make three consented model choices from a changing permitted tool list. The model can nominate up to five discovered identities for article-account lookup. The worker validates these arguments and controls coordinates, source hosts and publication. Wikipedia and Wikidata are related metadata sources. UNESCO designation, curated institutional references and community recollections carry separate labels. Goal-specific ranking recognizes named places and official designation requests. A structural audit checks selected claims and their links before review.

Worker checkpoints persist in PostgreSQL. A scanner can reclaim an expired lease and restore completed observations. After explicit approval, a separate read verifies the persisted URLs and locations. [Architecture and security](ARCHITECTURE.md)

## Evidence

- The 32-scenario comparison used shared captured sources and real provider calls in the AI-enabled arm. Both revised arms met 25 goals, versus five for the previous workflow. The year-scored run accepted 32 model decisions and showed no paired goal gains over deterministic policy. All three Agra cases passed in both revised arms. [Method and raw results](BENCHMARK.md)
- Added institutional references for Sanchi and Konârak describe periods. The app continues to fetch live UNESCO register entries when available. [Sanchi](https://whc.unesco.org/en/list/524/) · [Konârak](https://whc.unesco.org/en/list/246/)
- Full test results, the recorded demo, and the itemized assessment are in the [release review](RELEASE_REVIEW.md).

## Release

The [public source repository](https://github.com/shubhamcore/nishaan-lighthouse) is public. The HTTPS Cloud pilot passed production migration, live research, approval, read-back and private media withdrawal checks. Physical Android/iPhone trials, user evaluation, independent historical review and formal submission remain pending. [Submission checklist](SUBMISSION.md) · [Field protocol](FIELD_VALIDATION.md)
