# S02: Streaks & Calendar Heatmap

**Goal:** Accurate streak calculation and a visual calendar showing completion history.
**Demo:** User who completed habits 5 days in a row sees "🔥 5" streak badge. Calendar shows green-shaded days for completions.

## Must-Haves

- Streak calculation engine (current streak, longest streak, per-habit)
- Streak display on each habit row and in stats view
- Calendar heatmap view (GitHub contribution-graph style)
- Stats tab showing overall consistency %, streaks, total completions

## Verification

- Create a habit, mark complete for 5 consecutive days (simulate via data) → streak shows 5
- Skip a day → streak resets to 0, longest streak preserved at 5
- Calendar shows completed days in green, missed in gray, future days dimmed
- Stats view shows accurate consistency percentage

## Tasks

- [ ] **T01: Streak calculation engine** `est:45m`
  - Why: Core logic that powers streak display, badges, and future gamification
  - Files: `Services/StreakCalculator.swift`
  - Do: Calculate current streak (consecutive days ending today/yesterday). Calculate longest streak ever. Calculate consistency % (completions / days since creation). Handle edge cases: new habit (0 days), habit created today, timezone boundaries. Pure functions, easily testable.
  - Verify: Unit-style manual verification with test data — consecutive days, gaps, single day
  - Done when: Streak values are accurate for all edge cases

- [ ] **T02: Streak display in habit rows** `est:30m`
  - Why: Users need instant feedback on their consistency
  - Files: `Views/HabitRowView.swift`
  - Do: Add streak badge to habit row (🔥 N for active streaks ≥ 2). Show subtle indicator for 1-day streak. Animate streak count change when completing a habit.
  - Verify: Complete habit → streak increments. Visual badge appears at 2+ days.
  - Done when: Streak displays correctly and updates on completion

- [ ] **T03: Calendar heatmap view** `est:1h`
  - Why: Visual progress is the #1 retention driver per research — users need to see their history
  - Files: `Views/CalendarHeatmapView.swift`
  - Do: Grid layout showing past 3 months (or scrollable). Each day cell colored by completion ratio (0% = gray, partial = light green, 100% = dark green). Today highlighted. Tap a day to see which habits were completed. Smooth scrolling performance.
  - Verify: Simulated data shows correct coloring. Today is highlighted. Scrolling is smooth.
  - Done when: Heatmap renders accurately for 3+ months of data

- [ ] **T04: Stats tab** `est:45m`
  - Why: Gives users the "delayed feedback" that James Clear identifies as critical for habit formation
  - Files: `Views/StatsView.swift`
  - Do: Overall consistency % (big number, prominent). Current best streak across all habits. Total completions count. Per-habit mini stats (streak, consistency). Embed calendar heatmap at top. Clean layout with clear hierarchy.
  - Verify: Stats match actual completion data. View renders cleanly with 0, 1, and many habits.
  - Done when: Stats tab shows accurate data and looks clean

## Files Likely Touched

- `Tendril/Services/StreakCalculator.swift`
- `Tendril/Views/HabitRowView.swift` (streak badge)
- `Tendril/Views/CalendarHeatmapView.swift`
- `Tendril/Views/StatsView.swift`
- `Tendril/Views/ContentView.swift` (Stats tab wiring)
