# Security and privacy — prototype limitations

Do not use this prototype for sensitive or production data without an independent review. Configure a real operator User-Agent, strong moderator secret, TLS, shared edge rate limiting, request monitoring, backups, retention, deletion/recovery procedures and identity/authorization appropriate to the deployment. `NISHAAN_TESTING=1` disables write limiting and must never be used on a public deployment.

Tokens are held in browser `sessionStorage`, not an HttpOnly cookie; users cannot recover a lost token. The local limiter and worker bound are per process and do not protect a multi-instance deployment. There is no complete deletion or data-subject access workflow. Community withdrawal unpublishes the record and deletes photo and audio files on success, but text and transcripts remain in the private task record. Normalizing audio metadata cannot anonymise spoken words. Model/gateway operators and map/source providers can receive the data described in the UI. Live-source checks validate identifiers, coordinates and provenance, not the factual truth or independence of sources.

Report suspected issues privately to the deployment operator. No security contact has been configured for this local prototype; do not post credentials or personal data in a public issue.
