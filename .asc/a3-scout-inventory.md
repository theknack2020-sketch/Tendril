# Phase A3 Scout Inventory — Accessibility Debt

**Scout date:** 2026-04-10
**Scope:** H1 (hardcoded fonts), H2 (missing a11y labels), H3 (HealthKitManager concurrency), H8 (dark-force removal)
**Workers:** 4 parallel (A, B, C, D)

---

## Metric Totals
- Hardcoded font sizes: **163** (audit count verified exact)
- Missing a11y labels on `Image(systemName:)`: **~78** confirmed missing (audit's ~95 was slightly conservative)
- `print(` in Services/: **6** (5 HealthKitManager + 1 SubscriptionManager)
- `@unchecked Sendable` instances: **4** (HealthKitManager, NotificationManager, SubscriptionManager, ThemeManager)
- `.preferredColorScheme(.dark)` instances: **2** (PaywallView:71, OnboardingView:146)

---

## H1 — Hardcoded Font Mapping

General recommendation table (apply per size):

| Size | Recommended text style |
|---|---|
| 9-10pt | `.caption2` |
| 11-12pt | `.caption` or `.footnote` |
| 13-14pt | `.footnote` |
| 15-16pt | `.subheadline` or `.callout` |
| 17pt | `.body` |
| 18-20pt | `.headline` |
| 22pt | `.title3` |
| 24-28pt | `.title2` |
| 32-34pt | `.title` |
| 36-44pt | `.largeTitle` |
| 46pt+ | `@ScaledMetric(relativeTo: .largeTitle) var heroSize: CGFloat = <value>` |

Preserve weight/design modifiers (e.g., `.bold`, `.rounded`, `.monospacedDigit()`).

### Worker A — TodayView family files

- `TodayView.swift:161` — 13pt medium rounded → `.footnote.weight(.medium)`
- `TodayView.swift:256` — 15pt bold rounded → `.subheadline.weight(.bold)`
- `TodayView.swift:291` — 12pt semibold → `.footnote.weight(.semibold)`
- `TodayView.swift:294` — 13pt bold rounded → `.footnote.weight(.bold)`
- `TodayView.swift:299` — 9pt heavy rounded → `.caption2.weight(.heavy)`
- `TodayView.swift:310` — 12pt medium rounded monospaced → `.footnote.weight(.medium).monospacedDigit()`
- `TodayView.swift:367` — 18pt semibold → `.headline.weight(.semibold)`
- `TodayView.swift:369` — 15pt semibold rounded → `.subheadline.weight(.semibold)`
- `TodayView.swift:400` — 42pt → `@ScaledMetric(relativeTo: .largeTitle) var heroSize = 42`
- `TodayView.swift:406` — 24pt bold rounded → `.title2.weight(.bold)`
- `TodayView.swift:410` — 15pt → `.subheadline`
- `TodayView.swift:423` — 18pt semibold → `.headline.weight(.semibold)`
- `TodayView.swift:425` — 16pt semibold rounded → `.callout.weight(.semibold)`
- `StatsView.swift:234` — 9pt bold rounded → `.caption2.weight(.bold)`
- `StatsView.swift:367` — 15pt semibold rounded → `.subheadline.weight(.semibold)`
- `StatsView.swift:422` — 9pt bold rounded → `.caption2.weight(.bold)`
- `StatsView.swift:515` — 13pt semibold rounded monospaced → `.footnote.weight(.semibold).monospacedDigit()`
- `StatsView.swift:520` — 13pt rounded monospaced → `.footnote.monospacedDigit()`
- `StatsView.swift:627` — 30pt bold rounded monospaced → `@ScaledMetric(relativeTo: .title) var statsSize = 30` with `.monospacedDigit()`
- `HabitRowView.swift:117` — 16pt semibold rounded → `.callout.weight(.semibold)`
- `HabitRowView.swift:138` — 9pt → `.caption2`
- `HabitRowView.swift:171` — 22pt bold rounded monospaced → `.title3.weight(.bold).monospacedDigit()`
- `HabitRowView.swift:178` — 12pt semibold → `.footnote.weight(.semibold)`
- `CompletionCircle.swift:45` — `size * 0.4` relative, keep relative (no change)
- `TimerView.swift:124` — 32pt → `.title2` or `@ScaledMetric(relativeTo: .title2) var timerSize = 32`
- `TimerView.swift:200` — 56pt light → `@ScaledMetric(relativeTo: .largeTitle) var largeTimerSize = 56`
- `TimerView.swift:216` — 64pt light rounded → `@ScaledMetric(relativeTo: .largeTitle) var heroTimerSize = 64`
- `CalendarHeatmapView.swift:67` — 9pt → `.caption2`
- `CalendarHeatmapView.swift:171` — 9pt → `.caption2`
- `CalendarHeatmapView.swift:179` — 9pt → `.caption2`

### Worker B — Paywall + Onboarding + Achievement files

- `PaywallView.swift:122` — 52pt medium → `@ScaledMetric(relativeTo: .largeTitle) var paywallHeroSize = 52`
- `PaywallView.swift:134` — 52pt medium → reuse `paywallHeroSize`
- `PaywallView.swift:153` — 28pt bold rounded → `.title2.weight(.bold)`
- `PaywallView.swift:174` — 11pt → `.caption`
- `PaywallView.swift:181` — 13pt bold rounded → `.footnote.weight(.bold)`
- `PaywallView.swift:189` — 13pt medium → `.footnote.weight(.medium)`
- `PaywallView.swift:213` — 13pt semibold → `.footnote.weight(.semibold)`
- `PaywallView.swift:218` — 13pt semibold → `.footnote.weight(.semibold)`
- `PaywallView.swift:223` — 13pt bold rounded → `.footnote.weight(.bold)`
- `PaywallView.swift:253` — 14pt → `.callout`
- `PaywallView.swift:259` — 14pt medium → `.callout.weight(.medium)`
- `PaywallView.swift:268` — 12pt medium rounded → `.footnote.weight(.medium)`
- `PaywallView.swift:272` — 12pt bold → `.footnote.weight(.bold)`
- `PaywallView.swift:277` — 11pt medium → `.caption.weight(.medium)`
- `PaywallView.swift:284` — 12pt bold → `.footnote.weight(.bold)`
- `PaywallView.swift:378` — 17pt bold rounded → `.body.weight(.bold)`
- `PaywallView.swift:441` — 18pt → `.headline`
- `PaywallView.swift:444` — 10pt medium → `.caption2.weight(.medium)`
- `PaywallView.swift:607` — 10pt → `.caption2`
- `PaywallView.swift:609` — 11pt bold rounded → `.caption.weight(.bold)`
- `PaywallView.swift:627` — 16pt semibold rounded → `.callout.weight(.semibold)`
- `PaywallView.swift:632` — 12pt medium → `.footnote.weight(.medium)`
- `PaywallView.swift:636` — 12pt → `.footnote`
- `PaywallView.swift:644` — 20pt bold rounded monospaced → `.title3.weight(.bold).monospacedDigit()`
- `OnboardingView.swift:110` — 15pt medium rounded → `.subheadline.weight(.medium)`
- `OnboardingView.swift:182` — 34pt bold rounded → `.title.weight(.bold)`
- `OnboardingView.swift:218` — 64pt medium → `@ScaledMetric(relativeTo: .largeTitle) var onboardingHeroSize = 64`
- `OnboardingView.swift:235` — 64pt medium → reuse `onboardingHeroSize`
- `OnboardingView.swift:302` — 16pt semibold → `.callout.weight(.semibold)`
- `OnboardingView.swift:309` — 16pt medium rounded → `.callout.weight(.medium)`
- `OnboardingView.swift:336` — 34pt bold rounded → `.title.weight(.bold)`
- `OnboardingView.swift:354` — 17pt rounded → `.body`
- `OnboardingView.swift:406` — 12pt medium → `.footnote.weight(.medium)`
- `OnboardingView.swift:409` — 13pt medium rounded → `.footnote.weight(.medium)`
- `OnboardingView.swift:496` — 17pt semibold rounded → `.body.weight(.semibold)`
- `OnboardingView.swift:500` — 14pt semibold → `.callout.weight(.semibold)`
- `AchievementBadgeView.swift:177` — 36pt → `@ScaledMetric(relativeTo: .title) var badgeSize = 36`

### Worker C — Settings + AddHabit + supporting files

- `SettingsView.swift:52` — 18pt → `.headline`
- `SettingsView.swift:66` — 16pt semibold rounded → `.callout.weight(.semibold)`
- `SettingsView.swift:76` — 12pt semibold → `.footnote.weight(.semibold)`
- `SettingsView.swift:113` — 16pt semibold → `.callout.weight(.semibold)`
- `SettingsView.swift:119` — 15pt semibold rounded → `.subheadline.weight(.semibold)`
- `SettingsView.swift:122` — 12pt rounded → `.footnote`
- `SettingsView.swift:129` — 13pt bold rounded monospaced → `.footnote.weight(.bold).monospacedDigit()`
- `SettingsView.swift:154` — 16pt semibold → `.callout.weight(.semibold)`
- `SettingsView.swift:160` — 15pt semibold rounded → `.subheadline.weight(.semibold)`
- `SettingsView.swift:163` — 12pt rounded → `.footnote`
- `SettingsView.swift:242` — 16pt → `.callout`
- `SettingsView.swift:259` — 11pt medium rounded → `.caption.weight(.medium)`
- `SettingsView.swift:374` — 22pt → `.title3`
- `SettingsView.swift:387` — 16pt semibold rounded → `.callout.weight(.semibold)`
- `SettingsView.swift:442` — 16pt → `.callout`
- `SettingsView.swift:499` — 11pt → `.caption`
- `SettingsView.swift:519` — 11pt → `.caption`
- `SettingsView.swift:531` — 14pt → `.callout`
- `SettingsView.swift:539` — 12pt semibold → `.footnote.weight(.semibold)`
- `SettingsView.swift:589` — 14pt bold → `.callout.weight(.bold)`
- `SettingsView.swift:601` — 14pt → `.callout`
- `SettingsView.swift:608` — 10pt variable-weight → `.caption2.weight(isSelected ? .semibold : .medium)`
- `AddHabitView.swift:112` — 40pt → `@ScaledMetric(relativeTo: .title) var habitIconSize = 40`
- `AddHabitView.swift:242` — 16pt → `.callout`
- `AddHabitView.swift:245` — 11pt medium rounded → `.caption.weight(.medium)`
- `WeeklyReviewView.swift:102` — 32pt → `.title2` (or `@ScaledMetric` if heroic)
- `WeeklyReviewView.swift:243` — 64pt bold rounded monospaced → `@ScaledMetric(relativeTo: .largeTitle) var reviewHeroSize = 64` with `.monospacedDigit()`
- `WeeklyReviewView.swift:286` — 14pt → `.callout`
- `WeeklyReviewView.swift:290` — 12pt medium → `.footnote.weight(.medium)`
- `WeeklyReviewView.swift:295` — 17pt bold rounded → `.body.weight(.bold)`
- `WeeklyReviewView.swift:300` — 12pt → `.footnote`
- `WeeklyReviewView.swift:350` — 9pt bold rounded → `.caption2.weight(.bold)`
- `WeeklyReviewView.swift:356` — 10pt medium → `.caption2.weight(.medium)`
- `WeeklyReviewView.swift:400` — 14pt → `.callout`
- `WeeklyReviewView.swift:406` — 13pt medium → `.footnote.weight(.medium)`
- `WeeklyReviewView.swift:430` — 12pt semibold rounded monospaced → `.footnote.weight(.semibold).monospacedDigit()`
- `WeeklyReviewView.swift:517` — 32pt → `.title2`
- `WeeklyReviewView.swift:522` — 15pt semibold rounded → `.subheadline.weight(.semibold)`
- `WeeklyReviewView.swift:552` — 14pt semibold → `.callout.weight(.semibold)`
- `WeeklyReviewView.swift:555` — 15pt bold rounded → `.subheadline.weight(.bold)`
- `WeeklyReviewView.swift:565` — 20pt → `.title3`
- `WeeklyReviewView.swift:572` — 10pt medium rounded → `.caption2.weight(.medium)`
- `WeeklyReviewView.swift:587` — 13pt semibold rounded → `.footnote.weight(.semibold)`
- `WeeklyReviewView.swift:589` — 11pt rounded → `.caption`
- `WeeklyReviewView.swift:601` — 13pt rounded → `.footnote`
- `ProgramBrowserView.swift:23` — 32pt → `.title2`
- `ProgramBrowserView.swift:28` — 24pt bold rounded → `.title2.weight(.bold)`
- `ProgramBrowserView.swift:31` — 14pt rounded → `.callout`
- `ProgramBrowserView.swift:124` — 48pt → `@ScaledMetric(relativeTo: .title) var programIconSize = 48`
- `ProgramBrowserView.swift:129` — 17pt bold rounded → `.body.weight(.bold)`
- `ProgramBrowserView.swift:132` — 13pt rounded → `.footnote`
- `ProgramBrowserView.swift:173` — 20pt → `.title3`
- `ProgramBrowserView.swift:180` — 16pt bold rounded → `.callout.weight(.bold)`
- `ProgramBrowserView.swift:184` — 10pt → `.caption2`
- `ProgramBrowserView.swift:190` — 12pt rounded → `.footnote`
- `ProgramBrowserView.swift:198` — 11pt semibold rounded → `.caption.weight(.semibold)`
- `ProgramBrowserView.swift:210` — 10pt → `.caption2`
- `ProgramBrowserView.swift:212` — 11pt medium rounded → `.caption.weight(.medium)`
- `ProgramBrowserView.swift:267` — variable `isLocked ? 12 : 14` → `.font(isLocked ? .footnote : .callout)`
- `ProgramBrowserView.swift:269` — 14pt semibold rounded → `.callout.weight(.semibold)`
- `AccountabilityView.swift:85` — 17pt bold rounded → `.body.weight(.bold)`
- `AccountabilityView.swift:89` — 28pt bold rounded monospaced → `.title2.weight(.bold).monospacedDigit()`
- `AccountabilityView.swift:117` — 18pt bold rounded monospaced → `.headline.weight(.bold).monospacedDigit()`
- `AccountabilityView.swift:120` — 10pt medium rounded → `.caption2.weight(.medium)`
- `AccountabilityView.swift:136` — 14pt semibold → `.callout.weight(.semibold)`
- `AccountabilityView.swift:138` — 15pt semibold rounded → `.subheadline.weight(.semibold)`
- `AccountabilityView.swift:158` — 12pt medium rounded → `.footnote.weight(.medium)`
- `AccountabilityView.swift:168` — 10pt medium rounded → `.caption2.weight(.medium)`
- `AccountabilityView.swift:192` — 15pt bold rounded → `.subheadline.weight(.bold)`
- `AccountabilityView.swift:212` — 14pt semibold rounded → `.callout.weight(.semibold)`
- `AccountabilityView.swift:214` — 12pt rounded → `.footnote`
- `AccountabilityView.swift:229` — 14pt semibold rounded → `.callout.weight(.semibold)`
- `AccountabilityView.swift:233` — 11pt rounded → `.caption`
- `AccountabilityView.swift:271` — 50pt → `@ScaledMetric(relativeTo: .largeTitle) var accountHeroSize = 50`
- `AccountabilityView.swift:300` — 17pt rounded → `.body`
- `MoodPickerView.swift:18` — 15pt semibold rounded → `.subheadline.weight(.semibold)`
- `MoodPickerView.swift:22` — 12pt medium rounded → `.footnote.weight(.medium)`
- `MoodPickerView.swift:42` — 28pt → `.title2`
- `MoodPickerView.swift:46` — 10pt medium rounded → `.caption2.weight(.medium)`
- `MoodPickerView.swift:83` — 13pt medium rounded → `.footnote.weight(.medium)`
- `GardenView.swift:136` — 10pt bold → `.caption2.weight(.bold)`
- `GardenView.swift:200` — 9pt bold → `.caption2.weight(.bold)`
- `GardenView.swift:285` — 14pt bold rounded → `.callout.weight(.bold)`
- `GardenView.swift:301` — 14pt bold rounded → `.callout.weight(.bold)`
- `GardenView.swift:351` — 14pt bold → `.callout.weight(.bold)`
- `GardenView.swift:631` — 11pt semibold rounded → `.caption.weight(.semibold)`
- `GardenView.swift:798` — variable 9pt → `.caption2.weight(isCurrent ? .bold : .regular)`
- `GardenView.swift:829` — 18pt bold rounded → `.headline.weight(.bold)`
- `GardenView.swift:832` — 10pt medium → `.caption2.weight(.medium)`
- `StreakShareCard.swift:43` — 14pt semibold rounded → `.callout.weight(.semibold)`
- `StreakShareCard.swift:49` — 11pt medium rounded → `.caption.weight(.medium)`
- `StreakShareCard.swift:77` — 32pt → `.title2`
- `StreakShareCard.swift:85` — 80pt bold rounded → `@ScaledMetric(relativeTo: .largeTitle) var streakHeroSize = 80`
- `StreakShareCard.swift:90` — 18pt semibold rounded → `.headline.weight(.semibold)`
- `StreakShareCard.swift:96` — 15pt medium rounded → `.subheadline.weight(.medium)`
- `StreakShareCard.swift:116` — 11pt medium rounded → `.caption.weight(.medium)`

---

## H2 — Missing A11y Label Policy

For each `Image(systemName:)` call in the worker's scope:
1. If it's **decorative** (bullet point, icon next to already-labeled text, chevron arrow): add `.accessibilityHidden(true)`
2. If it's **inside a `Label(...)` construct**: no change (Label handles a11y from its text)
3. If it's **inside a `Button(action: ...)`** without other text: add `.accessibilityLabel("<action verb>")` on the Button, e.g. `.accessibilityLabel("Add habit")`, `.accessibilityLabel("Dismiss paywall")`
4. If it's **state-dependent** (checkmark when selected, lock when locked): either `.accessibilityHidden(true)` (if parent conveys meaning) or dynamic label like `.accessibilityLabel(isEarned ? "Earned: \(name)" : "Locked achievement")`

### Per-worker targets (sample — workers should grep their own files for completeness)

**Worker B (PaywallView + OnboardingView + AchievementBadgeView):**
- `PaywallView.swift:121` leaf.fill — decorative → `.accessibilityHidden(true)`
- `PaywallView.swift:133` leaf.fill — decorative → `.accessibilityHidden(true)`
- `PaywallView.swift:173` star.fill — decorative bullet → `.accessibilityHidden(true)`
- `PaywallView.swift:252` variable icon — decorative with row text → `.accessibilityHidden(true)`
- `PaywallView.swift:271` checkmark — row state → `.accessibilityHidden(true)` (text conveys)
- `PaywallView.swift:276` xmark — row state → `.accessibilityHidden(true)`
- `PaywallView.swift:283` checkmark — row state → `.accessibilityHidden(true)`
- `PaywallView.swift:440` variable plan icon → `.accessibilityHidden(true)` (plan label conveys)
- `PaywallView.swift:606` crown.fill — premium badge → `.accessibilityHidden(true)` (adjacent "Premium" text)
- `PaywallView.swift:647` selection indicator → `.accessibilityHidden(true)` (radio state conveyed by parent)
- `OnboardingView.swift:217` variable feature icon → `.accessibilityHidden(true)`
- `OnboardingView.swift:234` variable card icon → `.accessibilityHidden(true)`
- `OnboardingView.swift:301` bullet list icon → `.accessibilityHidden(true)`
- `OnboardingView.swift:405` variable mode icon → `.accessibilityHidden(true)`
- `OnboardingView.swift:499` arrow.right → `.accessibilityHidden(true)`
- `AchievementBadgeView.swift:65` achievement icon earned → `.accessibilityLabel("Achievement: \(achievement.name)")`
- `AchievementBadgeView.swift:72` achievement icon detail → `.accessibilityHidden(true)` (redundant)
- `AchievementBadgeView.swift:76` lock.fill locked → `.accessibilityLabel("Achievement locked")`
- `AchievementBadgeView.swift:176` variable earned/locked → `.accessibilityLabel(isEarned ? "Earned: \(achievement.name)" : "Locked achievement")`

**Workers A, C:** Run this grep on your assigned files:
```
rg -n "Image\(systemName:" <file>
```
Apply the policy above. For each match, decide decorative vs labeled and emit the minimal change.

---

## H3 — HealthKitManager Concurrency Fix Plan

**File:** `/Users/ufuk/IOS/Tendril/Tendril/Services/HealthKitManager.swift`

**Current signature:**
```swift
@Observable
final class HealthKitManager: @unchecked Sendable {
    static let shared = HealthKitManager()
    // ...mutable state accessed only from @MainActor methods...
    private let store: HKHealthStore?
    private var observerQueries: [String: HKObserverQuery] = [:]
    var isAvailable: Bool
    var authorizationStatus: [String: Bool] = [:]
    var todayValues: [String: Double] = [:]
    @MainActor func requestAuthorization(for:) async -> Bool { ... }
    @MainActor func fetchTodayValue(for:) async -> Double { ... }
    @MainActor func refreshTodayValues(for:) async { ... }
    @MainActor func observeChanges(for:onChange:) { ... }
    @MainActor func stopObserving() { ... }
}
```

**Target signature:**
```swift
@Observable
@MainActor
final class HealthKitManager {
    static let shared = HealthKitManager()
    // remove @unchecked Sendable
    // remove @MainActor from individual methods (class-level subsumes)
    nonisolated private let store: HKHealthStore?  // immutable, safe anywhere
    // mutable state stays as-is (implicitly main-isolated now)
    // method bodies unchanged
}
```

### print() migrations to `os.Logger`

Add near the top of the file (after imports):
```swift
import OSLog
private let healthLogger = Logger(subsystem: "com.ufuk.tendril", category: "health")
```

Then replace:
- `HealthKitManager.swift:~91` `print("[Tendril] HealthKit authorization failed: \(error.localizedDescription)")` → `healthLogger.error("Authorization failed: \(error.localizedDescription, privacy: .public)")`
- `HealthKitManager.swift:~125` `print("[Tendril] HealthKit fetch error (\(key)): ...")` → `healthLogger.error("Fetch error for \(key, privacy: .public): \(error.localizedDescription, privacy: .public)")`
- `HealthKitManager.swift:~160` mindfulSession observer error → `healthLogger.error("Mindful session observer error: \(error.localizedDescription, privacy: .public)")`
- `HealthKitManager.swift:~177` generic observer error → `healthLogger.error("Observer error for \(key, privacy: .public): \(error.localizedDescription, privacy: .public)")`
- `HealthKitManager.swift:~208` mindful fetch error → `healthLogger.error("Mindful fetch error: \(error.localizedDescription, privacy: .public)")`

### Other Services to sweep for print()
- `SubscriptionManager.swift` — 1 print (migrate similarly with `category: "subscription"`)
- Any other `print(` hit in `Tendril/Services/` — worker should grep and migrate all of them

### @unchecked Sendable sweep (verify only, don't touch unless obviously safe)
- NotificationManager: all methods `@MainActor`, state main-isolated — likely safe to promote to class-level `@MainActor`
- SubscriptionManager: likely safe
- ThemeManager: likely safe
- **Action for Worker D:** promote HealthKitManager (confirmed plan). For the other 3, verify state + method contracts; if fully main-isolated, promote class-level `@MainActor`. If unsure, leave alone and note for later phase.

---

## H8 — Dark-Force Removal Plan

### PaywallView.swift:71
Delete the line: `.preferredColorScheme(.dark)`
Verify no downstream color assumptions break:
- Line 81: `.foregroundStyle(.white.opacity(0.5))` — explicit white, visible in both modes, OK
- Other text uses `.primary` / `.secondary` — safe
After removal: test `snapshot_ui` in both light and dark modes.

### OnboardingView.swift:146
Delete the line: `.preferredColorScheme(.dark)`
Verify no hardcoded colors:
- Page gradients use system colors with `.blue`, `.purple` — adapt per scheme via semantic rendering
- No hardcoded white-on-dark found
After removal: test both modes.

---

## Worker Dispatch Ownership (file-level, no overlap)

### Worker A — TodayView family
- `TodayView.swift`
- `StatsView.swift`
- `ContentView.swift`
- `Views/Components/HabitRowView.swift`
- `Views/Components/CompletionCircle.swift`
- `Views/Components/TimerView.swift`
- `Views/Components/CalendarHeatmapView.swift`

### Worker B — Paywall + Onboarding + Achievement
- `Views/PaywallView.swift`
- `Views/OnboardingView.swift`
- `Views/Components/AchievementBadgeView.swift`

### Worker C — Settings + AddHabit + supporting + Garden
- `Views/SettingsView.swift`
- `Views/AddHabitView.swift`
- `Views/WeeklyReviewView.swift`
- `Views/ProgramBrowserView.swift`
- `Views/AccountabilityView.swift`
- `Views/Components/MoodPickerView.swift`
- `Views/Components/IconPickerView.swift`
- `Views/Components/StreakShareCard.swift`
- `Views/Components/ShareSheet.swift`
- `Views/Garden/GardenView.swift`
- `Views/Garden/GardenElements.swift`
- `Views/PrivacyPolicyView.swift` (no H1/H2 edits expected)
- `Views/TermsOfUseView.swift` (no H1/H2 edits expected)

### Worker D — Services concurrency
- `Services/HealthKitManager.swift` (H3 + 5 print migrations)
- `Services/SubscriptionManager.swift` (1 print migration + optional `@MainActor` promotion if safe)
- `Services/NotificationManager.swift` (optional `@MainActor` promotion if safe)
- `Services/ThemeManager.swift` (optional `@MainActor` promotion if safe) — check if this file exists, may be `Design/TendrilTheme.swift`

### Files with no expected edits
- All `Models/*.swift`
- `Services/StreakCalculator.swift`
- `Services/GardenCalculator.swift`
- `Services/FeedbackManager.swift`
- `Services/DemoDataGenerator.swift`
- `Services/AppIntents.swift`
- `Services/LiveActivityManager.swift` (already fixed in A2)
- `Services/TelemetryService.swift`
- `Services/SoundManager.swift` (verify print sweep)
- `Design/TendrilTheme.swift` (unless ThemeManager lives here)
- `TendrilApp.swift`
- `Resources/*`

---

## Risks

1. File overlap: NONE — workers have disjoint file scope.
2. Semantic color replacements: NONE needed (H8 localized to PaywallView + OnboardingView, both already use semantic colors except one explicit `.white.opacity(0.5)` that's intentional).
3. SwiftData touches: NONE — A3 scope excludes Models.
4. Other `@unchecked Sendable` sweep: optional, Worker D decides per-file safety. Don't break things.
5. `CompletionCircle.swift:45` uses dynamic `size * 0.4` which is parametric — leave as-is (not a true hardcoded font).
