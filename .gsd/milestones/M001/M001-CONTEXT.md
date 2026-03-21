# M001: MVP — Core Habit Tracking

**Gathered:** 2026-03-21
**Status:** Ready for execution

## Project Description

Tendril is a premium, ad-free, privacy-first iOS habit tracker with mindfulness integration. This first milestone delivers a polished, shippable MVP that covers the core habit tracking loop with a premium feel.

## Why This Milestone

Users are frustrated with ad-laden, privacy-violating habit trackers (Me+: 12x "expensive_iap", 10x "too_many_ads" complaints). There's a clear gap for a mindful, premium, clean habit tracker. 7 independent market scans validated this opportunity.

## User-Visible Outcome

### When this milestone is complete, the user can:

- Create habits, check them off daily with satisfying animations
- See their streak and progress on a calendar heatmap
- Get a single daily reminder notification at their chosen time
- See progress on their home screen via widget
- Upgrade to premium via a clean paywall

### Entry point / environment

- Entry point: iOS app launched from home screen
- Environment: iPhone running iOS 17+
- Live dependencies involved: none (fully offline for MVP)

## Completion Class

- Contract complete means: all views render, data persists, widget updates, StoreKit paywall loads
- Integration complete means: habit creation → daily check-in → streak tracking → widget reflection works end-to-end
- Operational complete means: app launches clean, no crashes, data survives app restart

## Final Integrated Acceptance

To call this milestone complete, we must prove:

- User can create 3 habits, check them off over multiple days, and see accurate streaks
- Widget on home screen reflects today's progress in real time
- Paywall presents subscription options and handles purchase flow
- App feels premium: smooth animations, no jank, clean typography

## Risks and Unknowns

- SwiftData maturity — may hit edge cases with complex queries → mitigate by keeping model simple
- StoreKit 2 sandbox testing — subscription flows can be flaky in simulator → test on device

## Existing Codebase / Prior Art

- No existing code — greenfield project
- Market research in `.gsd/research/MASTER-STRATEGY.md`
- Competitor analysis in `/Users/ufuk/app-idea-finder/reports/deep_dives/`

> See `.gsd/DECISIONS.md` for all architectural and pattern decisions.

## Scope

### In Scope

- Xcode project setup with SwiftUI + SwiftData
- Habit model (name, icon, color, frequency, streak, completions)
- Today view with habit list and check-off interaction
- Streak counter and calendar heatmap
- Local notifications (single daily reminder)
- Home screen widget (WidgetKit)
- Settings screen (notification time, theme)
- Paywall screen (StoreKit 2)
- App icon and basic branding

### Out of Scope / Non-Goals

- CloudKit sync (M002)
- Apple Watch (M002)
- Zen garden companion (M002)
- Weekly/monthly reviews (M002)
- Localization (M003)
- Social features (M003)

## Technical Constraints

- iOS 17+ minimum
- No 3rd party dependencies for core functionality
- SwiftUI only (no UIKit)
- SwiftData for persistence

## Integration Points

- WidgetKit — widget reads from shared SwiftData container via App Group
- UserNotifications — local notification scheduling
- StoreKit 2 — subscription management

## Open Questions

- Exact icon/color palette — will iterate during S03 (polish slice)
