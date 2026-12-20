# Submission checklist — action required by the team

The authorized [GitHub repository](https://github.com/shubhamcore/nishaan-lighthouse) is the public source destination. The signed-in Cloud workspace is linked to project `nishaan`. Verify the public runtime at [the Cloud health route](https://nishaan.serverpod.space/api/health) and compare the reported `releaseCommit` with GitHub. The organizer form remains pending. Keep tokens, moderator credentials and participant details outside the public repository and this conversation.

## 1. Confirm eligibility and timing

- [ ] Confirm team size (the [live Unstop listing](https://unstop.com/hackathons/lighthouse-hackathon-chandigarh-university-cu-ajitgarh-punjab-1809486) says 2–5), registration and organizer deadlines. Each member should complete the required profile form with their own Unstop email.
- [ ] The listing displayed a 16–25 Dec build window, 30 Dec registration deadline and 1–10 Jan 2027 demo window TBD, with conflicting older cached dates and EST labels. Confirm exact dates and time zones with organizers.
- [ ] Read the [official guide](https://drive.google.com/file/d/18hU9VqRczVMDkk4Jk1Ul4Bp6UCsEou-N/view) directly, including its mandatory pre-start steps, originality/licensing and AI-disclosure expectations. This prototype used AI assistance and a conceptual AI-generated illustration; disclose that accurately. Team members, participant registration and any required pre-start actions have not been verified.

## 2. Run locally and review the project

- [ ] Follow [README](../README.md), use a disposable database, and run the tests sequentially on a constrained machine. Check [known limitations](ARCHITECTURE.md) and [licences](../NOTICE.md).
- [ ] Run a real-phone location and microphone permission test; review audio transcripts, screen reader navigation and moderation/withdrawal. A phone test is currently missing.
- [ ] Configure a Wikimedia User-Agent with a real operator contact. Review AI gateway terms and data handling. Obtain proper consent for all real media and avoid personal data.
- [ ] Replace scaffold production hosts/DB settings through the actual Cloud configuration; do not use `NISHAAN_TESTING=1` publicly. Set appropriate access controls and budget limits.

## 3. Deploy and verify the linked Serverpod Cloud project

1. Authenticate using the [official Cloud CLI setup](https://docs.serverpod.dev/cloud/getting-started/installation) and use the [event Cloud offer](https://serverpod.dev/to/lighthouse-console) if applicable. The Cloud sign-in must be completed by the account holder in their browser.
2. From the linked project/server folder, use the official [first launch guide](https://docs.serverpod.dev/cloud/getting-started/launch): `serverpod cloud auth login`, then `serverpod cloud launch`. Select a project, enable the database, and monitor upload, build and rollout. Costs/credits and plan must be reviewed by the account holder.
3. Cloud secret management differs by access method: this code reads `NISHAAN_CURATOR_KEY` and optional `NISHAAN_AI_KEY` through `Platform.environment`. Use a **secret environment variable**, not a `SERVERPOD_PASSWORD_...` password, for those names; for example consult the [variables and secrets docs](https://docs.serverpod.dev/cloud/concepts/passwords-secrets-env-vars) and use `serverpod cloud variable set --secret NAME --from-file <private-file>`. Configure non-sensitive `NISHAAN_USER_AGENT` as a variable. Restart/redeploy as documented. Never commit secret files.
4. Inspect `serverpod cloud deploy --wet-run --show-files` after linking: verify the non-hidden snapshot, `web/site`, generated server code and migrations are included, and local databases/secrets are not. Both Cloud packaging and build were verified for the pilot. Dockerfile dependency resolution was tested locally, but Docker itself was unavailable.
5. Verify migrations, HTTPS, storage provider, source calls, CSP, moderation, photo/audio and read-back on the actual deployed app with disposable data. Check no test-only mode or dummy key is active. Obtain the real Web URL and Cloud project ID from the Cloud console.
6. Commit the linked `scloud.yaml`, omit any scaffold Flutter-build hook for this HTML frontend, and deploy from a clean checkout. The manual GitHub Actions workflow writes the checkout SHA to an ignored package stamp. Verify that `assets/data/release-commit.txt` appears in the wet-run file list. After rollout, open `/api/health` and compare `releaseCommit` to the GitHub workflow SHA and submitted commit. A successful `databaseReady` check reads the migrated task table. Confirm managed private storage by uploading, retrieving, moderating and withdrawing a disposable contribution on the deployed server.
7. To reproduce the production smoke check, set `NISHAAN_PRODUCTION_CURATOR_KEY` in a private process environment and run `python tools/cloud_smoke.py --base https://nishaan.serverpod.space --commit <public-commit> --out <local-report.json>`. The script checks HTTPS, run mode, PostgreSQL, release SHA, live sources, approval, private photo/audio visibility, and deletes its synthetic contribution via withdrawal. Supply the authenticated Serverpod Cloud CLI executable with the `--cloud-cli` flag to independently query the managed private bucket before and after withdrawal.

## 4. Verify the public source and matching release

- [x] Prepare the public repository in the approved GitHub account. Exclude `config/passwords.yaml`, `.serverpod/`, API tokens, personal data, `node_modules/` and runtime caches.
- [ ] Reopen the published README and evidence while signed out before submitting. Consult the GitHub Actions run status separately from the local test report.
- [ ] Confirm the repo URL points to the actual commit used in the deployed build. An archive on Arena is not an accessible GitHub repository.

## 5. Submit and verify

- [ ] Use the [official submission form](https://tally.so/r/Dq1zMl); enter real participant details, track, an accessible GitHub URL, Cloud Web URL/project ID and any other requested fields. Page 1 was inspected; later pages and final form submission were not completed.
- [ ] Add the three-minute demo script or recording only in the format organizers request. Clearly label simulated outage, sample data and automated actions.
- [ ] Submit, retain the organizer's confirmation, and re-open each link unauthenticated. Do not claim submission until confirmation exists.
