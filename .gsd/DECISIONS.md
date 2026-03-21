# Decisions Register

<!-- Append-only. Never edit or remove existing rows.
     To reverse a decision, add a new row that supersedes it.
     Read this file at the start of any planning or research phase. -->

| # | When | Scope | Decision | Choice | Rationale | Revisable? |
|---|------|-------|----------|--------|-----------|------------|
| 1 | 2026-03-21 | Product | App name | Tendril | "ZenFlow" has 5 existing App Store entries. Tendril is clean, evokes growth/roots, works across languages | No |
| 2 | 2026-03-21 | Tech | UI framework | SwiftUI (iOS 17+) | Modern animations, fast iteration, SwiftData integration. iOS 17 covers 90%+ of active devices | No |
| 3 | 2026-03-21 | Tech | Persistence | SwiftData | Apple-native, works with CloudKit sync, no external dependency | Revisable if perf issues |
| 4 | 2026-03-21 | Tech | Sync | CloudKit | Free, encrypted, no server cost, no user accounts needed | No |
| 5 | 2026-03-21 | Tech | Payments | StoreKit 2 | Modern async API, handles subscription compliance automatically | No |
| 6 | 2026-03-21 | Product | Monetization model | Freemium + sub + lifetime | Free tier: 3 habits. Premium: $4.99/mo, $29.99/yr, $49.99 lifetime. Based on market research showing 2-5% conversion typical | Prices revisable |
| 7 | 2026-03-21 | Product | Privacy stance | No 3rd party SDKs, on-device default | Core differentiator vs competitors. Clean privacy nutrition label. TelemetryDeck only if analytics needed | No |
| 8 | 2026-03-21 | Product | Minimum iOS | iOS 17 | SwiftData requires 17+, interactive widgets require 17+, App Intents improvements in 17 | No |
| 9 | 2026-03-21 | Product | Companion concept | Zen garden (not pet) | Finch owns the pet space. Garden = growth metaphor, matches "Tendril" brand, appeals to adult audience | Revisable |
| 10 | 2026-03-21 | Product | Target audience | Mindful adults 25-45 | Atomic Habits readers, privacy-conscious, willing to pay for quality. Not teens, not gamers | No |
