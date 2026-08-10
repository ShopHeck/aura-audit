# Aura Audit

Aura Audit is an iOS-first SwiftUI entertainment app with a live Cloudflare Worker and a schema-constrained GPT-4.1-mini aura-reading flow. The production build is configured for `https://aura-audit-worker.michaelheckert.workers.dev`.

## What is included

- SwiftUI onboarding/home screen
- Consent screen with safety and photo-handling acknowledgements
- Photos picker flow
- Camera placeholder flow
- Mock face-validation service
- Loading screen with rotating funny messages
- Live AI Aura Audit result screen with resilient local fallback
- Private local Aura Journal with seven-day momentum
- Side-quest completion feedback and a 12-tone Aura Spectrum
- 1080x1920 vertical share-card renderer
- Settings screen with privacy/support links
- Cloudflare-ready backend client for `/v1/health` and `/v1/modes`
- Remote audit client for `/v1/audits` with local mock fallback
- Deployed Worker with D1, KV, R2, AI Gateway, and per-IP rate limiting
- Worker `/v1/audits` route with strict JSON schema, blocked-term safety fallback, and metadata-only D1 writes
- Local D1 migration for install, audit, entitlement, usage, and safety-report metadata
- Privacy manifest declaring app-private UserDefaults use with Apple required reason `CA92.1`

## App Store safety posture

- Results are fictional entertainment only.
- The app does not score attractiveness.
- The app does not insult body features.
- The app does not make health, identity, or worth claims.
- Raw selected photos are kept in memory for the current prototype and are not stored by default.
- Aura Journey stores generated text, colors, timestamps, and quest completion locally; it never stores the selfie and can be cleared from Settings.
- AI calls go through the Cloudflare Worker only. Do not put OpenAI keys or backend secrets in the iOS app.
- The Worker stores audit metadata only; it does not store raw image bytes.

## Requirements

- Xcode 26.5 or newer
- iOS Simulator runtime
- XcodeGen if you want to regenerate the project from `project.yml`
- Node.js/npm for the backend Worker

## Open and run in Xcode

1. Open `AuraAudit.xcodeproj` in Xcode.
2. Select the `AuraAudit` scheme.
3. Choose an iPhone simulator.
4. Press Run.
5. Tap through the flow:
   - Start Aura Audit
   - Accept the consent toggles
   - Pick a photo or use the camera placeholder
   - Wait for the animated analysis screen
   - Generate a live AI result
   - Create a share card

## Regenerate the Xcode project

Run this after changing `project.yml` or adding files:

```sh
xcodegen generate
```

## Build and test from Terminal

The local verification used DerivedData under `/tmp` to avoid macOS file-provider attributes in the workspace interfering with simulator test-bundle signing.

```sh
xcodebuild \
  -project AuraAudit.xcodeproj \
  -scheme AuraAudit \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -derivedDataPath /tmp/aura-audit-derived-data \
  test
```

Compile-only:

```sh
xcodebuild \
  -project AuraAudit.xcodeproj \
  -scheme AuraAudit \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -derivedDataPath /tmp/aura-audit-derived-data \
  build
```

## GitHub iOS build and TestFlight automation

When a pull request into `main` is merged, `.github/workflows/ios-build-after-merge.yml` checks out the exact merge commit, selects Xcode 26.5, regenerates the Xcode project, verifies generated files are committed, and runs the iOS tests on an iPhone 17 Pro simulator. After tests pass, a serialized deployment job uses the dedicated `testflight` environment to create an automatically signed Release archive and upload it to App Store Connect with a unique CI build number.

The workflow can also be started manually from the GitHub Actions tab. Apple credentials are not committed to this repository; the required environment variable, secret names, account setup, and first-upload checklist are documented in [`docs/testflight-ci-setup.md`](docs/testflight-ci-setup.md).

## iOS backend mode

`AURA_BACKEND_BASE_URL` in `project.yml` points to the deployed production Worker. After changing the URL, run `xcodegen generate` and rebuild. The app calls `/v1/health`, `/v1/modes`, and `/v1/audits`; if the Worker is unavailable, it falls back to local results instead of breaking the scan flow.

## Backend setup

Install dependencies:

```sh
cd backend
npm install
```

Generate Worker binding types after changing `wrangler.jsonc`:

```sh
npx wrangler types
```

Run checks:

```sh
npm run check
npx wrangler deploy --dry-run
```

Run the D1 migration locally:

```sh
npx wrangler d1 migrations apply aura_audit_d1 --local
```

The checked-in Wrangler configuration contains the production resource bindings but no secret values. The `OPENAI_API_KEY` Worker secret is installed from the repository's Infisical development profile; do not place it in the iOS app or commit a populated `.dev.vars` file.

To deploy a backend update:

1. Run `npm run check` and `npx wrangler deploy --dry-run`.
2. Apply new D1 migrations with `npx wrangler d1 migrations apply aura_audit_d1 --remote`.
3. Deploy with `npx wrangler deploy`.
4. If the provider credential changes, install it with the scoped Infisical agent workflow documented in `AGENTS.md`.

## Live AI notes

The Worker uses its authenticated Cloudflare AI binding to call OpenAI through the default AI Gateway. Gateway caching and content logging are disabled for audit requests. The Worker asks OpenAI for a schema-constrained result, applies a local blocked-term fallback, stores metadata rather than raw images, and rate-limits generation to 10 requests per minute per client IP.

## Milestone 4/5 manual setup notes

- Create the StoreKit product `app.auraaudit.premium.lifetime` in App Store Connect.
- Add a StoreKit configuration file for local purchase testing if you want simulator-only purchase QA before App Store Connect products are live.
- Add the AdMob app and ad unit IDs in Google AdMob before adding the SDK to the project.
- Replace placeholder privacy/support URLs with live web pages.
- Prepare App Privacy labels based on final data use after real backend deployment.
- Run TestFlight QA before App Store submission.

## Later code integration notes

- Add AdMob and StoreKit behind dedicated interfaces so the SwiftUI flow does not depend directly on SDK calls.
- Keep raw selfie persistence opt-in only, with clear consent and deletion behavior.
