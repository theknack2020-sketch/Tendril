# M002: Growth Features — Retention & Engagement

**Gathered:** 2026-03-21
**Status:** Ready for execution

## Project Description

Add the retention and engagement features that make Tendril sticky beyond Day 30. Zen garden companion, weekly reviews, streak freeze, and CloudKit sync. These are the features that differentiate Tendril from generic habit trackers.

## Why This Milestone

Research shows:
- Virtual companions → 47% higher daily check-in (Finch data)
- Streaks + milestones → 35% reduction in D30 churn
- Weekly reviews create natural re-engagement moments
- CloudKit sync enables multi-device (iPhone + iPad)
- These features also drive premium conversion (streak freeze, advanced analytics)

## User-Visible Outcome

### When this milestone is complete, the user can:

- Watch their zen garden grow as they complete habits consistently
- See a weekly review summary every Sunday
- Use streak freeze to protect streaks during busy days
- Sync data across iPhone and iPad via iCloud
- Earn achievement badges for milestones (7, 30, 100 days)

### Entry point / environment

- Entry point: iOS app, all features integrated into existing tabs
- Environment: iPhone/iPad running iOS 17+
- Live dependencies involved: CloudKit (iCloud sync)

## Risks and Unknowns

- Zen garden visual design — needs to feel premium, not childish
- CloudKit sync with SwiftData — relatively new API surface, possible edge cases
- Weekly review timing — cron-like scheduling on iOS is limited

## Existing Codebase / Prior Art

- M001 MVP: `Tendril/` — all views, models, services
- Research: `.gsd/research/habit-tracker-retention-strategy.md`
- Finch competitor analysis: `/Users/ufuk/app-idea-finder/reports/deep_dives/`

## Scope

### In Scope

- Zen garden companion view (grows with consistency)
- Weekly review (auto-generated summary)
- Achievement badges (7, 30, 100 day milestones)
- Streak freeze (premium feature)
- CloudKit sync via SwiftData

### Out of Scope / Non-Goals

- Apple Watch (defer to M002.5 or M003)
- Social features (M004)
- AI coaching (M005)
- Monthly review (include in S02 as extension of weekly)
