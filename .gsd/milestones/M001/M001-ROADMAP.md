# M001: MVP — Core Habit Tracking

**Vision:** Ship a polished, premium-feeling habit tracker MVP that nails the core loop: create habits, check them off with satisfying feedback, track streaks, and see progress at a glance. Clean enough to submit to App Store.

## Success Criteria

- User can create, edit, delete, and reorder habits
- Daily check-in with smooth, satisfying tap-to-complete animations
- Streak counter displays accurately across days
- Calendar heatmap shows completion history
- Home screen widget shows today's progress
- Single daily push notification at user-set time
- Paywall presents 3 subscription tiers (monthly/annual/lifetime)
- App launches in < 1 second, zero crashes in normal usage
- Privacy nutrition label: "Data Not Collected"

## Key Risks / Unknowns

- SwiftData with App Groups for widget data sharing — less documented pattern
- StoreKit 2 sandbox reliability for subscription testing

## Proof Strategy

- SwiftData + App Group → retire in S01 by proving widget reads habit data from shared container
- StoreKit 2 flow → retire in S04 by proving purchase flow completes in sandbox

## Verification Classes

- Contract verification: Xcode previews + manual testing on simulator
- Integration verification: widget ↔ main app data flow, notification scheduling
- Operational verification: app launch, data persistence across restarts
- UAT / human verification: animations feel premium, overall UX is clean

## Milestone Definition of Done

This milestone is complete only when all are true:

- All 5 slices completed and verified
- Full habit lifecycle works (create → track → streak → widget)
- Paywall functional with StoreKit 2
- App is App Store submission-ready (icon, screenshots mockable, no crashes)
- Manual walkthrough of complete user flow passes

## Slices

- [x] **S01: Habit CRUD & Daily Check-in** `risk:high` `depends:[]`
  > After this: User can create habits, tap to complete them, and see them persist across app restarts. SwiftData + App Group pattern proven.
- [x] **S02: Streaks & Calendar Heatmap** `risk:medium` `depends:[S01]`
  > After this: User sees accurate streak counts and a visual calendar showing their completion history over time.
- [x] **S03: Design Polish & Animations** `risk:medium` `depends:[S01]`
  > After this: App feels premium — smooth check-off animations, refined typography, color themes, app icon.
- [x] **S04: Widget & Notifications** `risk:medium` `depends:[S01]`
  > After this: Home screen widget shows today's habit progress. Daily push notification fires at user-chosen time.
- [x] **S05: Paywall & Settings** `risk:low` `depends:[S01,S03]`
  > After this: User can view subscription options, initiate purchase via StoreKit 2, and configure app settings. App is submission-ready.

## Boundary Map

### S01 → S02

Produces:
- `Habit` SwiftData model with `completions: [Date]` relationship
- `HabitStore` or ModelContext patterns for querying completion data
- Shared App Group container configuration

Consumes:
- nothing (first slice)

### S01 → S03

Produces:
- Working Today view with habit list and check-off interaction
- Base SwiftUI view structure and navigation

Consumes:
- nothing (first slice)

### S01 → S04

Produces:
- Shared App Group SwiftData container (widget reads this)
- `Habit` model with today's completion status queryable

Consumes:
- nothing (first slice)

### S03 → S05

Produces:
- Design system (colors, typography, spacing, theme support)
- Polished UI components reusable in paywall and settings

Consumes:
- S01 base views
