# Phase A4 Scout Inventory — In-App Review + TipKit

**Scout date:** 2026-04-10
**Scope:** C4 — wire `ReviewManager` service with positive-action gate, integrate TipKit with 5 tips
**Workers:** 2 parallel (A ReviewManager, B TipKit) — dispatched AFTER A3 converges (A3 touches some of the same files for H1/H2)

---

## Moment-of-Delight Trigger Map

### `.allHabitsDone`
- **TodayView.swift:91** — after `FeedbackManager.shared.allDoneHaptic()` call
- Context: `onChange` of `completedCount` reaches `habits.count`, triggers `showAllDoneCelebration = true`
- **Insertion:** add `ReviewManager.shared.recordPositiveAction(.allHabitsDone)` right after the haptic call

### `.weeklyReviewCompleted`
- **WeeklyReviewView.swift:73-76** — "Done" button calls `dismiss()`
- **Insertion:** add `ReviewManager.shared.recordPositiveAction(.weeklyReviewCompleted)` before `dismiss()`

### `.achievementUnlocked`
- Achievement computation is REACTIVE, not event-driven. Options:
  - **Option A (preferred):** in `TelemetryService.achievementUnlocked(id:)` (if such a method exists — scout found it referenced around line 89-90), add `ReviewManager.shared.recordPositiveAction(.achievementUnlocked)`.
  - **Option B:** in `StatsView` AchievementsSection (~line 440), use `@State private var previousEarned: Set<Achievement> = []` and `.onChange(of: earnedAchievements) { old, new in let newlyEarned = new.subtracting(old); if !newlyEarned.isEmpty { ReviewManager.shared.recordPositiveAction(.achievementUnlocked) } }`
- **Decision:** Use Option A if `TelemetryService.achievementUnlocked` exists as a method; otherwise fall back to Option B.

### `.streakMilestone(Int)`
- Streak is computed reactively in `StreakCalculator.currentStreak(habits:)`. No milestone event.
- **Insertion:** In `TelemetryService.habitCompleted(habitName:streakDays:)` (if signature includes `streakDays` — scout confirms line ~50-54), add:
  ```swift
  if [7, 14, 30, 60, 100].contains(streakDays) {
      ReviewManager.shared.recordPositiveAction(.streakMilestone(streakDays))
  }
  ```
- **Risk:** if `streakDays` parameter doesn't exist, worker should check `StreakCalculator` call sites instead (HabitRowView, TodayView) and use `onChange`.

### `.gardenStageUnlocked`
- Stage is computed reactively in `GardenCalculator.calculateStage(habits:)`. No event.
- **Insertion:** In `GardenView` (around where `stage` is read, line ~15-17 or ~38-48):
  ```swift
  @State private var previousStage: GardenStage = .barren
  ...
  .onChange(of: stage) { old, new in
      if new.rawValue > old.rawValue {
          ReviewManager.shared.recordPositiveAction(.gardenStageUnlocked)
      }
      previousStage = new
  }
  ```
- Guard against false positive on first render (initialize `previousStage` from current stage, not `.barren`, or use an `isFirstAppearance` flag).

### `.firstHabitCreated`
- **AddHabitView.swift:~523** — `modelContext.insert(habit)` call
- **Insertion:** before or after insert:
  ```swift
  if existingHabits.isEmpty {
      ReviewManager.shared.recordPositiveAction(.firstHabitCreated)
  }
  ```
- Needs `@Query private var existingHabits: [Habit]` at view level (may already exist).

---

## Existing Gate-Logic Precedents

- `@AppStorage("hasCompletedOnboarding")` in `TendrilApp.swift:42`
- `@AppStorage("hapticsEnabled")` in `FeedbackManager.swift:7, 27`
- `@AppStorage("soundEnabled")` in `SoundManager.swift`
- `@AppStorage("appTheme")` in `TendrilTheme.swift`
- `UserDefaults["accountability_partners"]` in `AccountabilityView.swift:336`

**No existing review counter.** ReviewManager introduces its own keys:
- `tendril.review.positiveActionCount` (Int)
- `tendril.review.lastPromptDate` (Double — timeIntervalSince1970)
- `tendril.review.lastPromptVersion` (String — e.g., "2.0.0")
- `tendril.review.firstLaunchDate` (Double — timeIntervalSince1970)

---

## ReviewManager API (target)

```swift
import Foundation
import OSLog
import StoreKit
import UIKit

enum PositiveAction: Sendable {
    case allHabitsDone
    case weeklyReviewCompleted
    case achievementUnlocked
    case streakMilestone(Int)
    case gardenStageUnlocked
    case firstHabitCreated
}

@MainActor
final class ReviewManager {
    static let shared = ReviewManager()

    // UserDefaults keys
    private enum Keys {
        static let positiveActionCount = "tendril.review.positiveActionCount"
        static let lastPromptDate = "tendril.review.lastPromptDate"
        static let lastPromptVersion = "tendril.review.lastPromptVersion"
        static let firstLaunchDate = "tendril.review.firstLaunchDate"
    }

    private let defaults = UserDefaults.standard
    private let logger = Logger(subsystem: "com.ufuk.tendril", category: "review")

    private init() {
        // On first launch ever, stamp firstLaunchDate
        if defaults.double(forKey: Keys.firstLaunchDate) == 0 {
            defaults.set(Date().timeIntervalSince1970, forKey: Keys.firstLaunchDate)
        }
    }

    /// Call at every moment-of-delight. Increments counter + evaluates gate.
    func recordPositiveAction(_ action: PositiveAction) {
        let count = defaults.integer(forKey: Keys.positiveActionCount) + 1
        defaults.set(count, forKey: Keys.positiveActionCount)
        logger.debug("Positive action: \(String(describing: action), privacy: .public) (count now \(count))")
        evaluateAndPrompt()
    }

    private func evaluateAndPrompt() {
        let count = defaults.integer(forKey: Keys.positiveActionCount)
        guard count >= 3 else { return }

        let firstLaunch = defaults.double(forKey: Keys.firstLaunchDate)
        let daysSinceInstall = (Date().timeIntervalSince1970 - firstLaunch) / 86_400
        guard daysSinceInstall >= 3 else { return }

        let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        let lastPromptVersion = defaults.string(forKey: Keys.lastPromptVersion) ?? ""
        guard currentVersion != lastPromptVersion else { return }

        // Apple limits requestReview to 3 per 365 days anyway, but add our own throttle
        let lastPromptDate = defaults.double(forKey: Keys.lastPromptDate)
        let daysSinceLastPrompt = (Date().timeIntervalSince1970 - lastPromptDate) / 86_400
        guard daysSinceLastPrompt >= 120 else { return }

        // All gates passed → request review
        if let windowScene = UIApplication.shared.connectedScenes
            .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene
        {
            AppStore.requestReview(in: windowScene)
            defaults.set(Date().timeIntervalSince1970, forKey: Keys.lastPromptDate)
            defaults.set(currentVersion, forKey: Keys.lastPromptVersion)
            logger.info("Review prompt requested for version \(currentVersion, privacy: .public)")
        }
    }
}
```

Worker A may adapt (e.g., use `SKStoreReviewController` fallback for iOS < 18, add telemetry hooks, etc.).

---

## TipKit Attachment Surfaces

### StreakFreezeTip
- **File:** `HabitRowView.swift` (around line 17-49 — the main habit button + swipe-to-share)
- **Tip trigger:** when any habit's `currentStreak >= 7`
- **Rule:**
  ```swift
  struct StreakFreezeTip: Tip {
      @Parameter static var hasSeen: Bool = false
      var title: Text { Text("Streak protection") }
      var message: Text? { Text("Your 7-day streak is safe — use a freeze to skip a day without losing progress.") }
      var rules: [Rule] { [#Rule(Self.$hasSeen) { $0 == false }] }
  }
  ```
- **Attachment:** `.popoverTip(StreakFreezeTip())` on the main button (line 17)
- **Invalidation:** call `StreakFreezeTip.hasSeen = true` when shown OR when user visits the streak settings

### WeeklyReviewTip
- **File:** `StatsView.swift:~48` (weeklyReviewButton)
- **Trigger:** after user has at least 7 days of habit data AND hasn't opened weekly review yet
- **Rule:**
  ```swift
  struct WeeklyReviewTip: Tip {
      @Parameter static var weeklyReviewViewed: Bool = false
      var title: Text { Text("See your weekly pattern") }
      var message: Text? { Text("Your first weekly review is ready — find out which days you showed up.") }
      var rules: [Rule] { [#Rule(Self.$weeklyReviewViewed) { $0 == false }] }
  }
  ```
- **Attachment:** `.popoverTip(WeeklyReviewTip())` on the button
- **Invalidation:** set `WeeklyReviewTip.weeklyReviewViewed = true` in `WeeklyReviewView.onAppear`

### PremiumThemeTip
- **File:** `SettingsView.swift:~553` (locked theme button inside themePickerGrid)
- **Trigger:** user is free tier AND taps a locked theme
- **Rule:**
  ```swift
  struct PremiumThemeTip: Tip {
      @Parameter static var tappedLocked: Bool = false
      var title: Text { Text("Premium themes") }
      var message: Text? { Text("Unlock 8 garden themes with Tendril Pro.") }
      var rules: [Rule] { [#Rule(Self.$tappedLocked) { $0 == true }] }
  }
  ```
- **Attachment:** `.popoverTip(PremiumThemeTip())` on the locked theme button
- **Trigger:** set `PremiumThemeTip.tappedLocked = true` when locked theme tapped

### GardenStageTip
- **File:** `Views/Garden/GardenView.swift:~38-48`
- **Trigger:** when garden stage transitions upward
- **Rule:**
  ```swift
  struct GardenStageTip: Tip {
      @Parameter static var stageUpgraded: Bool = false
      var title: Text { Text("Your garden is growing") }
      var message: Text? { Text("Keep your streaks alive and watch it bloom into its next stage.") }
      var rules: [Rule] { [#Rule(Self.$stageUpgraded) { $0 == true }] }
  }
  ```
- **Attachment:** `.popoverTip(GardenStageTip(), arrowEdge: .top)` on the main garden container
- **Trigger:** set `GardenStageTip.stageUpgraded = true` in the `.onChange(of: stage)` handler Worker A adds

### HealthKitAutoTrackTip
- **File:** `AddHabitView.swift:~399-414` (Apple Health section, "Allow Health Access" button)
- **Trigger:** user selects a health-linked habit type for the first time
- **Rule:**
  ```swift
  struct HealthKitAutoTrackTip: Tip {
      @Parameter static var firstHealthHabit: Bool = false
      var title: Text { Text("Hands-free tracking") }
      var message: Text? { Text("When you link a habit to Apple Health, Tendril auto-completes it when you hit your goal.") }
      var rules: [Rule] { [#Rule(Self.$firstHealthHabit) { $0 == true }] }
  }
  ```
- **Attachment:** `.popoverTip(HealthKitAutoTrackTip())` on the Apple Health section header or button
- **Trigger:** set `HealthKitAutoTrackTip.firstHealthHabit = true` when a health-linked habit type is selected in the form

---

## Tips.configure() Init Point

**File:** `Tendril/TendrilApp.swift`
**Location:** Inside `init()`, immediately after `TelemetryService.initialize()` and BEFORE the ModelContainer setup.

```swift
init() {
    TelemetryService.initialize()

    // TipKit — feature discovery. Must run before any view with .popoverTip renders.
    try? Tips.configure([
        .displayFrequency(.daily),
        .datastoreLocation(.applicationDefault)
    ])

    // ... existing ModelContainer setup ...
}
```

Worker A may add `ReviewManager.shared` warm-up call here too (lazy-initializes the singleton and stamps firstLaunchDate on first ever launch). Not required — the first `recordPositiveAction` call triggers the same init.

---

## Redundant/Conflicting Patterns

**None found.** Codebase is clean:
- No existing `SKStoreReviewController` / `AppStore.requestReview` calls (audit confirmed 0 matches)
- No existing TipKit usage (audit confirmed 0 matches for `import TipKit` / `TipView` / `popoverTip`)
- No custom review prompt dialogs or onboarding tutorial overlays

Workers can add cleanly without refactoring existing code.

---

## Worker Dispatch Plan

### Worker A — ReviewManager service + trigger integration

**Creates:**
- `Tendril/Services/ReviewManager.swift` (new file — see API section above)

**Edits:**
1. `Tendril/TendrilApp.swift` init — optional warm-up call `_ = ReviewManager.shared` (not required)
2. `Tendril/Views/TodayView.swift:91-92` after `allDoneHaptic()` → `ReviewManager.shared.recordPositiveAction(.allHabitsDone)`
3. `Tendril/Views/WeeklyReviewView.swift:~75` before `dismiss()` → `ReviewManager.shared.recordPositiveAction(.weeklyReviewCompleted)`
4. `Tendril/Views/AddHabitView.swift:~523` in save() when existingHabits empty → `ReviewManager.shared.recordPositiveAction(.firstHabitCreated)`
5. `Tendril/Services/TelemetryService.swift:~50-54` inside `habitCompleted(habitName:streakDays:)` → streak milestone check (see trigger map above)
6. `Tendril/Services/TelemetryService.swift:~89-90` inside `achievementUnlocked(id:)` if it exists → `ReviewManager.shared.recordPositiveAction(.achievementUnlocked)`
7. `Tendril/Views/Garden/GardenView.swift:~38-48` add `@State previousStage` + `.onChange(of: stage)` handler for `.gardenStageUnlocked`

### Worker B — TipKit integration

**Creates:**
- `Tendril/Services/Tips.swift` (new file — contains all 5 Tip definitions)

**Edits:**
1. `Tendril/TendrilApp.swift` init — add `try? Tips.configure([...])` (see init point above)
2. `Tendril/Views/Components/HabitRowView.swift:~17-49` attach `StreakFreezeTip` popover
3. `Tendril/Views/StatsView.swift:~48` attach `WeeklyReviewTip` popover on weeklyReviewButton
4. `Tendril/Views/SettingsView.swift:~553` attach `PremiumThemeTip` popover on locked theme button
5. `Tendril/Views/Garden/GardenView.swift:~38-48` attach `GardenStageTip` popover (must coordinate with Worker A which adds `.onChange(of: stage)` in the same area)
6. `Tendril/Views/AddHabitView.swift:~399-414` attach `HealthKitAutoTrackTip` popover

**Also set the `.hasSeen` / `.tappedLocked` / etc. parameter values in the relevant views' actions** — e.g., `WeeklyReviewView.onAppear` sets `WeeklyReviewTip.weeklyReviewViewed = true`; `SettingsView` locked-theme tap handler sets `PremiumThemeTip.tappedLocked = true`; etc.

### Shared file ownership (TendrilApp.swift, GardenView.swift)

**TendrilApp.swift:**
- Worker A: optional `_ = ReviewManager.shared` warm-up (can skip)
- Worker B: `Tips.configure(...)` call

These are independent lines; workers can write them sequentially (Worker B goes first with Tips.configure, Worker A appends warm-up after if needed).

**GardenView.swift:**
- Worker A: `.onChange(of: stage)` handler that increments ReviewManager + sets `GardenStageTip.stageUpgraded = true`
- Worker B: `.popoverTip(GardenStageTip())` modifier on garden container

These are NOT independent — Worker B's tip depends on Worker A's trigger. **Coordination:** Worker A runs first (adds the state + onChange handler), then Worker B adds the popover modifier + inserts the `GardenStageTip.stageUpgraded = true` line inside Worker A's onChange block.

**AddHabitView.swift:**
- Worker A: `.firstHabitCreated` trigger in save()
- Worker B: `HealthKitAutoTrackTip` popover attached to health section
- Independent. Both can touch the file sequentially.

**StatsView.swift:**
- Worker A: `.achievementUnlocked` trigger (if Option B) — watch earnedAchievements diff
- Worker B: `WeeklyReviewTip` popover on weeklyReviewButton
- Independent.

---

## Risks

1. **Achievement detection state diffing** — Worker A must add `@State private var previousEarned: Set<Achievement>` in StatsView if using Option B. Initialize carefully to avoid first-render false positives.

2. **Garden stage initial false positive** — the `previousStage` state's initial value matters. If init to `.barren` and current stage is already `.sprouting`, the first onChange could fire. Solution: use an `@State var hasInitialized = false` guard and set `previousStage = stage` on first onChange without firing the action.

3. **Streak milestone re-firing** — if user completes habit at streak=7, then misses day 8, streak resets to 1. Next 7-day crossing fires the action again. This is FINE (user genuinely achieved another milestone).

4. **Tips.configure() timing** — must run before any view with `.popoverTip` renders. TendrilApp.init is safe. Worker B must verify no popover-bearing View is initialized in a static context.

5. **Parameter invalidation for tips** — TipKit parameters like `hasSeen` persist across launches. Worker B must set them correctly to avoid tips appearing repeatedly.

6. **File overlap with A3 Wave 1** — A4 runs AFTER A3 converges. Do not dispatch A4 in parallel with A3. Files like HabitRowView, StatsView, GardenView, SettingsView, AddHabitView are touched by both phases.
