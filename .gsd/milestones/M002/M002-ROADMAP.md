# M002: Growth Features — Retention & Engagement

**Vision:** Transform Tendril from a functional tracker into an emotionally engaging daily companion. Users should feel invested in their garden, protected by streak freeze, and guided by weekly insights.

## Success Criteria

- Zen garden visually evolves based on habit consistency (at least 4 growth stages)
- Weekly review auto-generates every Sunday with actionable summary
- Streak freeze is purchasable and protects a streak for 1 missed day
- Achievement badges appear at 7, 30, and 100 day milestones
- Data syncs seamlessly between iPhone and iPad via iCloud
- All new features integrate cleanly into existing UI without feeling bolted on

## Key Risks / Unknowns

- Zen garden rendering performance with many visual elements
- CloudKit + SwiftData sync reliability and conflict resolution

## Proof Strategy

- Zen garden rendering → retire in S01 by proving smooth animation with 4 growth stages
- CloudKit sync → retire in S04 by proving data appears on second device

## Slices

- [x] **S01: Zen Garden Companion** `risk:high` `depends:[]`
  > After this: User sees a garden that grows from bare soil through 4 stages based on their overall consistency. Completing habits makes the garden bloom.
- [x] **S02: Weekly Review & Achievements** `risk:medium` `depends:[S01]`
  > After this: User gets a weekly review card every Sunday with consistency stats, best/worst habits, and earns badges at streak milestones.
- [x] **S03: Streak Freeze** `risk:low` `depends:[]`
  > After this: Premium users can activate streak freeze to protect their streak for 1 missed day. Freeze count visible in settings.
- [x] **S04: CloudKit Sync** `risk:high` `depends:[]`
  > After this: User's habits and completions sync automatically between iPhone and iPad via iCloud.

## Boundary Map

### S01 → S02

Produces:
- Garden growth level calculation based on consistency
- GardenView component embeddable in other views

### S02 uses:
- Habit completions data from M001 models
- StreakCalculator from M001

### S03 modifies:
- Habit model (adds freezeCount, lastFreezeDate)
- StreakCalculator (accounts for frozen days)

### S04 modifies:
- ModelContainer configuration (adds CloudKit)
- TendrilApp.swift (ModelContainer init)
