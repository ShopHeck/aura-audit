# Aura Audit Build Roadmap

## Current Status
- Milestones 1-3 are implemented and live.
- The SwiftUI app is configured for the production Cloudflare Worker.
- GPT-4.1-mini audit generation is verified through the authenticated AI Gateway binding.
- D1, KV, R2, rate limiting, schema validation, and the local safety fallback are deployed.
- Aura Journey local journaling, seven-day momentum, side-quest completion, and the collectible Spectrum are implemented.
- Milestones 4 and 5 still require Apple, Google, and App Store account work.

## Milestone 1 - Static iOS Prototype
- [x] Create generated Xcode project.
- [x] Add distinctive SwiftUI screens and navigation.
- [x] Add photo picker and consent flow.
- [x] Add resilient demo fallback.
- [x] Add 1080x1920 share-card rendering.

## Milestone 2 - Cloudflare Backend
- [x] Create Worker, D1, KV, R2, and AI Gateway bindings.
- [x] Run the production D1 migration.
- [x] Deploy `/v1/health` and `/v1/modes`.
- [x] Connect the iOS app to the live backend.

## Milestone 3 - Real AI Audit
- [x] Install the OpenAI secret through scoped Infisical injection.
- [x] Call OpenAI through the authenticated Worker AI Gateway binding.
- [x] Enforce a strict JSON schema.
- [x] Add blocked-term safety fallback.
- [x] Store only non-image audit metadata.
- [x] Disable AI payload logging and caching for selfie requests.
- [x] Rate-limit audit generation per client IP.

## Milestone 3.5 - Healthy Retention
- [x] Save generated results locally without persisting selfies.
- [x] Add a pressure-free seven-day momentum instrument.
- [x] Add a private Aura Journal with lightweight palette patterns.
- [x] Add side-quest completion feedback and the Aura Spectrum collection.
- [x] Add an in-app control to clear the local Journey.

## Milestone 4 - Monetization
- Add StoreKit product: app.auraaudit.premium.lifetime.
- Gate premium modes.
- Add restore purchases.
- Add AdMob SDK.
- Hide ads for premium users.

## Milestone 5 - App Store
- Final icon and screenshots.
- Live privacy, terms, and support URLs.
- App privacy labels.
- TestFlight QA.
- Submit with review notes.
