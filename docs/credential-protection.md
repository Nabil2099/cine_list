# Provider credential migration

**Open production risk.** Flutter bundles the configured .env asset. The web workflow writes provider keys to that asset before compilation. GitHub Secrets and an ignored local file protect source control only. Assume credentials shipped to users are exposed. Avoid sharing even debug bundles containing live keys. Review provider usage, apply available restrictions and quotas, and revoke exposed keys as soon as possible. Revocation interrupts older clients until they migrate.

## Backend implementation plan

1. Use HTTPS Firebase Functions with separate TMDB and Gemini handlers. Store replacement provider keys in Secret Manager and grant each handler access only to its own secrets. Validate Firebase ID tokens and App Check tokens on the server. Use anonymous Firebase sessions for existing guest discovery without granting anonymous sessions community write access. Update the community rules to exclude anonymous sessions before enabling anonymous authentication.
2. Map TMDB operations to a fixed set of supported discovery, search, detail, provider and cast endpoints. Validate positive IDs, media types, page numbers and query lengths. Cache public responses. Keep upstream hosts and authorization under server control.
3. Accept typed Gemini requests for recommendations, streaming chat, consensus and cinema profiles. Limit history, image sizes, MIME types, tokens and execution time. Construct provider prompts and file-search configuration on the server. Preserve streaming cancellation and propagate safe retryable errors. Avoid logging private notes, prompts, image data, tokens and response bodies.
4. Enforce per-user and global quotas, with separate guest limits. Alert on provider spend, throttling, failed attestations and unusual request volume. Test denied requests, cancellation, unavailable providers, quota responses and expired sessions.
5. Point Flutter repositories at the validated handlers. Remove direct provider authorization, the .env asset, provider build variables and the deployment workflow step generating the file. Test staging bundles for residual keys. Cut traffic over, rotate remaining exposed keys, invalidate old public deployments and monitor auth errors and latency. Disable affected features on service failure instead of falling back to client credentials.

## Community follow-up

Before restoring reputation or new notifications, implement idempotent server handlers that verify the originating action, derive recipients and award points once. Keep direct client writes denied. Enforce review posting limits and validate watch status on the server before showing verification badges.
