# Tendril Habits — Full World-Class Release Plan

**Source audit:** `.asc/audit-report.md` (2026-04-10)
**Planning date:** 2026-04-10
**Target version:** **v2.0.0** (recommended — see §1) — every audit blocker, every high-priority gap, and every Tier-3 backlog item from audit §12 lands in one cumulative release.
**Mode:** plan only. No code, metadata, or ASC state changes until the user gives a go-ahead per track.

> This plan replaces the earlier v1.2.0 plan. The user asked for the "hepsi birden world-class" version, so Tier-3 items that were previously deferred are now in scope. The tracks below are designed so that unrelated work can run in parallel; the gate before submit requires every track to converge at world-class quality, not merely "PASS".

---

## 0. Locked Decisions (inherited + new)

1. **Bundle identity: GRANDFATHERED.** `com.ufuk.tendril`, `.watch`, `.widget`, `group.com.ufuk.tendril` all stay. Saved to `~/.claude/projects/-Users-ufuk/memory/project_tendril_bundle.md`. Not flagged again.
2. **Scope: maximum.** Audit §12 Tier-3 backlog IS in scope. No post-release follow-up plan; this is the single plan.
3. **Quality bar: ✅★ on every QG question, not merely ✅.** A question that says "haptic count ≥ 2 per screen" must actually be audited per-screen, not counted in aggregate.
4. **Release strategy: Path A** (reject approved v1.1.0, ship v2.0.0 directly). Rationale: audit §C2–C7 are broken, shipping v1.1.0 as-is publishes a known-broken product. Rejection in ASC is reversible before the version is released; once rejected, the slot frees up for v2.0.0.
5. **Localization: en-US only.** `project.yml` `knownRegions: [en, Base]`. The audit mention of "5 languages" was a subagent error. Full-locale ASO is NOT in scope. If the user wants to add localization later, that is a separate plan.
6. **Fastlane email:** moved to `ENV["ASC_USER_EMAIL"]` as a source-control hygiene fix (not an identity change). Bundle IDs are untouched.
7. **Versioning cosmetic:** v2.0.0 vs v1.2.0 — v2.0.0 signals the scope of change honestly. v1.2.0 is also fine if the user prefers to keep numbers conservative. Plan works either way; the agent will default to v2.0.0 unless the user says otherwise before Phase A1.

---

## 1. Version Strategy

v1.1.0 state (from `asc status` 2026-04-10):
- `appstore.state = READY_FOR_DISTRIBUTION`
- `review.state = COMPLETE` (submitted 2026-03-31)
- `releaseType = MANUAL`, phased release configured, **not yet released to users.**

**Agent recommendation: Path A — reject v1.1.0 → ship v2.0.0.**

- ✅ Never publishes a broken build.
- ✅ Clean slate for version numbering if `v2.0.0` is chosen.
- ✅ v1.1.0 has 0 reviews and no marketing commitment; zero user cost.
- ⚠️ Rejection is a destructive ASC operation. Agent will require explicit user confirmation before running `asc versions reject --confirm`.

Fallback paths (B release v1.1.0 then hotfix + feature, C release v1.1.0 then go straight to v2.0.0) are documented but NOT recommended — both ship a known-broken product to users who haven't downloaded the app yet.

---

## 2. Track Structure

Six tracks. Tracks A–E run in parallel after Phase A1 converges. Track F is the only strictly-sequential tail.

```
                          ┌─→ Track A  Foundation (fixes)
                          │
                          ├─→ Track B  Features (expansion)
Phase A1 Pre-flight ──────┼─→ Track C  Quality hardening          ──┐
                          │                                         │
                          ├─→ Track D  ASO + Go-to-market            ├─→ Track F
                          │                                         │   Submit
                          └─→ Track E  Operations                  ──┘
```

Inside each track, phases are mostly sequential, but heavy phases use 4–6 parallel subagent workers.

| Track | Purpose | Phases | Parallel workers (peak) |
|---|---|---|---|
| A | Fix what is broken / compliance | A1–A4 | 4 |
| B | Build what is half-done / world-class features | B1–B5 | 5 |
| C | Harden the codebase (tests, perf, arch) | C1–C4 | 4 |
| D | Win the shelf war (ASO, screenshots, events, CPPs) | D1–D6 | 2 |
| E | Ops platform (CI/CD, dashboards, review templates) | E1–E4 | 2 |
| F | Ship (QG → screenshots → submit) | F1–F4 | 0 |

**Peak concurrent workers across tracks: up to 17** (if Track A3, B1, C2, C3 all run simultaneously). Execution will likely rate-limit to ~6 at a time to keep context budget safe.

---

## Track A — Foundation (fixes)

### Phase A1 — Pre-flight & ASC state alignment
**Tier:** B | **Subagents:** 0 | **Blocks:** everything

1. **Confirm locked decisions** (§0) — explicit user "go". Agent halts until confirmed.
2. **Reject v1.1.0** via `asc versions reject --version-id 473c93eb-5058-413d-a41d-72c9d98837f5 --confirm`. **Requires explicit user re-confirmation** because it is destructive.
3. **Create v2.0.0** via `asc versions create --app 6760949423 --version 2.0.0 --platform IOS --confirm`.
4. **Bump `project.yml`:** `MARKETING_VERSION: "2.0.0"`, `CURRENT_PROJECT_VERSION: 4`.
5. **Fastlane email → env var:** edit `fastlane/Appfile` to use `ENV["ASC_USER_EMAIL"]`, document in `.env.example`.
6. **Git baseline:** `git_status` → `git_diff_unstaged` → if dirty, `git stash push -m "pre-v2.0.0"`. Start from clean HEAD.
7. **Build baseline:** `build_sim` (main app), `build_sim` (widget), `build_sim` (watch). All must pass before any parallel track begins.
8. **App profile scaffold:** create `~/.agents/app-profiles/tendril.md` from template if missing. Fill with real data (architecture pattern, color tokens, fonts, navigation pattern, lifecycle stage = LAUNCH / pre-LAUNCH).
9. **Session recovery:** update `~/.agents/recovery/last-session.md` with `App: Tendril Habits`, `Task: v2.0.0 Track A1`, `Screenshot State: NONE`.

**Deliverables:** v2.0.0 ASC slot exists, project.yml bumped, Fastlane cleaned, clean git baseline, all targets build, app profile exists, recovery updated.
**Gate G1 (to unblock Tracks A2–E4):** every item above ✅.

---

### Phase A2 — Submit blockers (C2, C3, C5, C6, C7)
**Tier:** C | **Subagents:** 1 scout (C5 privacy gap) | **Depends on:** A1

**Skills to load (`Read` tool, HARD STOP 4):** `/Users/ufuk/.agents/groups/submit.md`, `/Users/ufuk/.agents/groups/legal.md`, `/Users/ufuk/.agents/skills/asc-cli-usage/SKILL.md`, `/Users/ufuk/.agents/skills/asc-privacy-manifest/SKILL.md` (or equivalent).

**Steps (mostly sequential, scout runs in parallel to C6+C7):**

#### A2.1 — C2 Lifetime IAP `MISSING_METADATA`
- `asc iap list --app 6760949423 --output table` → confirm state.
- `asc iap get --product-id tendril.premium.lifetime --output json` → see missing fields.
- Agent drafts name, description, and review screenshot brief for Lifetime tier. **User provides the actual IAP review screenshot** (a simulator capture showing the Lifetime product in context).
- Push via `asc iap update` (or ASC web if CLI path is incomplete).
- Re-run `asc validate --strict` → Lifetime warning must clear.

#### A2.2 — C3 Subscription promotional images
- Agent drafts two concepts: (a) Gemini-generated garden/zen artwork per CLAUDE.md icon rule, (b) repurposed PaywallView hero gradient as 1024×1024 PNG.
- **User picks one path, approves final image.**
- Upload via `asc iap` or ASC MCP mutating tool (requires user confirm) or ASC web.
- Re-run `asc validate --strict` → both subscription image warnings clear.

#### A2.3 — C5 PrivacyInfo.xcprivacy gap audit (subagent scout)
**Scout subagent task:**
- Load `/Users/ufuk/.agents/skills/asc-privacy-manifest/SKILL.md`.
- Read `Tendril/Resources/PrivacyInfo.xcprivacy`.
- `asc app-privacy get --app 6760949423 --output json` → compare to manifest.
- `rg "TelemetryDeck|HealthKit|UserDefaults" --type swift` → enumerate actual privacy-impacting APIs.
- Check whether TelemetryDeck SPM dependency auto-merges its own `PrivacyInfo.xcprivacy` into the final build (inspect `build/DerivedData/.../Tendril.app/TelemetryDeck_TelemetryDeck.bundle/PrivacyInfo.xcprivacy`).
- Output: gap list — what's declared vs what the code actually does vs what the App Privacy questionnaire says.

Agent then applies the smallest-safe fix: either (a) leave as-is if TelemetryDeck auto-merges and Health is read-only, or (b) add explicit declarations for TelemetryDeck analytics / HealthKit reads as needed. Also sync ASC App Privacy questionnaire if it lags.

#### A2.4 — C6 Legal URL path mismatch
- `asc metadata pull --app 6760949423 --version 2.0.0 --dir ./metadata`.
- Read `privacyPolicyUrl` field from pulled metadata.
- Run `curl` against the exact URL in metadata + the known-good `/Tendril/privacy/` form. Determine which one is live.
- **Agent default fix:** update metadata to point to the live form (`/Tendril/privacy/`, `/Tendril/terms/`, `/Tendril/support/`). Alternative: add filename-based redirects to `docs/`. Default is simpler.
- `asc metadata validate --dir ./metadata` then `asc metadata push --dry-run`, then push.
- Post-push `curl` verification: all 3 URLs return 200.

#### A2.5 — C7 Live Activity `staleDate`
- Edit `Tendril/Services/LiveActivityManager.swift`.
- Replace `staleDate: nil` with day-end calculation:
  ```swift
  let endOfDay = Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: .now)
  ActivityContent(state: state, staleDate: endOfDay)
  ```
- Skills to load: `/Users/ufuk/.agents/skills/ios-live-activities/SKILL.md` (or the skill listed in the widget group).
- `build_sim` for widget extension target.

**Commit:** `fix: submit blockers (A2: C2 lifetime IAP, C3 promo images, C5 privacy, C6 legal URL, C7 live activity staleDate)`
**Gate G2 (to unblock F-phase):** `asc validate --strict` → 0 errors, 0 blocking warnings. `curl` on legal URLs → 200.

---

### Phase A3 — Accessibility baseline (H1, H2, H3, H8)
**Tier:** D | **Subagents:** 1 scout + 4 parallel workers | **Depends on:** A1 | **Parallel with:** A2, A4, B1, C1

**Skills to load (scout + each worker):** Tier 0 + `/Users/ufuk/.agents/skills/ios-accessibility/SKILL.md`, `/Users/ufuk/.agents/skills/swift-concurrency-pro/SKILL.md`, `/Users/ufuk/.agents/skills/swiftui-pro/SKILL.md`, `/Users/ufuk/.agents/groups/platform.md`.

#### A3.0 Scout pass (must complete before workers start)
Subagent enumerates:
- Every file with `.font(.system(size:` → file + line + current size + recommended text style.
- Every `Image(systemName:` without sibling `.accessibilityLabel` or `Label(…)` wrapper → file + line + recommended label copy (read surrounding context for intent).
- Outputs two structured lists (no CSV — inline in response).
- Assigns file ownership to workers A / B / C so no file appears in two worker scopes.

#### A3.1 Worker A — TodayView family
**Files:** `TodayView.swift`, `StatsView.swift`, `ContentView.swift`, `Views/Components/HabitRowView.swift`, `Views/Components/CompletionCircle.swift`, `Views/Components/TimerView.swift`, `Views/Components/CalendarHeatmapView.swift`
- Replace hardcoded fonts with `Font` text styles; preserve hierarchy with `.weight(...)`.
- Use `@ScaledMetric(relativeTo: .body)` where brand-critical custom sizes are justified.
- Add missing `.accessibilityLabel` per scout list.
- Ensure reduce motion is respected on every animated view.

#### A3.2 Worker B — Paywall + Onboarding + H8 dark-force removal
**Files:** `Tendril/Views/PaywallView.swift`, `Tendril/Views/OnboardingView.swift`, `Tendril/Views/Components/AchievementBadgeView.swift`
- Same font + a11y fixes.
- **H8 specifics:** remove `.preferredColorScheme(.dark)` from PaywallView:71 and OnboardingView:146. Make the premium glass / gradient effect work under both color schemes (may require semantic colors, asset catalog entries with light+dark variants).
- Verify with `snapshot_ui` in both light and dark mode after the change.

#### A3.3 Worker C — Settings + AddHabit + supporting
**Files:** `SettingsView.swift`, `AddHabitView.swift`, `WeeklyReviewView.swift`, `ProgramBrowserView.swift`, `AccountabilityView.swift`, `Views/Components/MoodPickerView.swift`, `Views/Components/IconPickerView.swift`, `Views/Components/StreakShareCard.swift`, `Views/Components/ShareSheet.swift`
- Font + a11y label fixes ONLY. The polish of the flat views (MoodPicker, IconPicker, ProgramBrowser) is Worker Phase B1.3 territory, not here.

#### A3.4 Worker D — H3 HealthKitManager concurrency fix
**Files:** `Tendril/Services/HealthKitManager.swift`
- Promote to `@MainActor final class HealthKitManager`.
- Remove `@unchecked Sendable`.
- Remove now-redundant `@MainActor` on individual methods.
- Migrate 5 `print(` calls to `os.Logger(subsystem: "com.ufuk.tendril", category: "health")`.
- Call sites that were off the main actor: wrap with `await` or `Task { @MainActor in ... }` as needed.
- `build_sim` under `SWIFT_STRICT_CONCURRENCY: complete` must pass with 0 warnings.

#### A3.5 Converge
- `build_sim` (main), `test_sim` (existing tests), `build_run_sim` on iPhone 16 Pro Max.
- `snapshot_ui` at system text size + accessibility xxxLarge → verify no truncation.
- `snapshot_ui` in light + dark mode → PaywallView readable in both.
- Commit: `fix: accessibility baseline (H1 dynamic type, H2 a11y labels, H3 healthkit isolation, H8 remove dark force)`
- **Gate G3a:** `rg '\.font\(\.system\(size:' --type swift` → count dropped significantly (from ~163 to < 25 justified @ScaledMetric cases). `rg '@unchecked Sendable' --type swift` → 0. `build_sim` under strict concurrency → 0 warnings.

---

### Phase A4 — Retention core (C4: In-App Review + TipKit)
**Tier:** C | **Subagents:** 1 scout + 2 parallel workers | **Depends on:** A1 | **Parallel with:** A2, A3, B1, C1

This is the single highest-ROI fix in the audit. Tendril has 0 reviews in 10 days because nothing prompts. Phase A4 ships a `ReviewManager` + TipKit integration.

**Skills to load:** `/Users/ufuk/.agents/groups/retention.md` + the 9 skills it lists. Specifically `/Users/ufuk/.agents/skills/tipkit/SKILL.md` and any review-prompt generator skill.

#### A4.0 Scout pass
- Find every "moment of delight" trigger: `TodayView.allDoneHaptic()`, `WeeklyReviewView` completion, `Achievement` unlock, streak milestones (7/14/30/60/100 day crossings).
- Check for existing counter / version tracking in UserDefaults.
- Report recommended `ReviewManager` API + trigger call sites.

#### A4.1 Worker A — ReviewManager service + trigger integration
- New file `Tendril/Services/ReviewManager.swift`:
  - `@MainActor final class ReviewManager`
  - `static let shared = ReviewManager()`
  - `func recordPositiveAction(_ action: PositiveAction)` enum: `.allHabitsDone`, `.weeklyReviewCompleted`, `.achievementUnlocked`, `.streakMilestone(Int)`
  - Internal counter + gate rules: (a) ≥ 3 positive actions this version, (b) ≥ 3 days since first launch, (c) not already prompted in this version, (d) app is in foreground, (e) not currently showing a sheet.
  - On gate pass: `AppStore.requestReview(in:)` (iOS 18+) with a fallback to `SKStoreReviewController.requestReview(in:)` for iOS 17.
  - Persist with UserDefaults keys: `tendril.review.lastPromptVersion`, `tendril.review.positiveActionCount`, `tendril.review.firstLaunchDate`.
- Wire call sites:
  - `TodayView.swift` after `allDoneHaptic()` → `recordPositiveAction(.allHabitsDone)`
  - `WeeklyReviewView.swift` on close button after user scrolled through → `recordPositiveAction(.weeklyReviewCompleted)`
  - `TelemetryService.achievementUnlocked(...)` callback → `recordPositiveAction(.achievementUnlocked)`
  - Streak milestone crossings in `StreakCalculator` listener → `recordPositiveAction(.streakMilestone(days))`
- Constraints: respect strict concurrency, no new force unwraps, no dead code, no TODO comments.

#### A4.2 Worker B — TipKit integration (3+ tips)
- New file `Tendril/Services/Tips.swift`:
  - `struct StreakFreezeTip: Tip` — shown when `currentStreak >= 7` AND `user hasn't opened streak-freeze menu yet`
  - `struct WeeklyReviewTip: Tip` — shown in `StatsView` when `week 1 stats available`
  - `struct PremiumThemeTip: Tip` — shown in `SettingsView` theme picker row when `user is free tier` AND `opened settings ≥ 3 times`
  - `struct GardenStageTip: Tip` — shown in `GardenView` when a new garden stage unlocks (seedling → sprout, etc.)
  - `struct HealthKitAutoTrackTip: Tip` — shown in `AddHabitView` when picking a health-linked habit for the first time
- Call `Tips.configure()` in `TendrilApp.init()` BEFORE any view renders.
- Attach tips to target views via `.popoverTip(_:)`.
- Constraints: TipKit requires iOS 17 — confirmed by deployment target. No retroactive fallback needed.

#### A4.3 Converge + smoke test
- `build_sim`, `test_sim`, `build_run_sim`.
- Manual smoke: complete all habits in TodayView → review prompt should NOT trigger on day 0 (gate fails `≥ 3 days since first launch`). Advance simulator date 4 days in settings → second "all done" triggers the prompt.
- `snapshot_ui` of StreakFreezeTip appearing after simulated 7-day streak state seeded via DemoDataGenerator.
- Commit: `feat: in-app review prompts + tipkit discovery (C4)`
- **Gate G3b:** `rg "requestReview|SKStoreReviewController|AppStore\.requestReview" --type swift | rg -v "ReviewManager.swift"` → ≥ 3 call sites outside the manager. `rg "TipView|popoverTip|import TipKit" --type swift` → ≥ 6 matches.

---

## Track B — Features (expansion)

### Phase B1 — Engagement core (H4, H5, H6, H7)
**Tier:** D | **Subagents:** 5 parallel workers | **Depends on:** A3 (a11y baseline) | **Parallel with:** B2, C2

Same structure as the earlier plan's Phase 5, slightly tightened.

**Skill loads:** `/Users/ufuk/.agents/groups/retention.md` (H4), `/Users/ufuk/.agents/groups/widget.md` (H5), `/Users/ufuk/.agents/groups/ui-polish.md` (H6), `/Users/ufuk/.agents/groups/platform.md` (H7), `/Users/ufuk/.agents/skills/app-intents/SKILL.md` (H5).

#### B1.1 Worker A — H4 multi-type push notifications
**File:** `Tendril/Services/NotificationManager.swift` (+ `SettingsView.swift` for toggles).

Add 4 new `UNNotificationCategory` identifiers:
1. **`streakAtRisk`** — evening trigger at user-configurable hour (default 8 PM local) when today has un-completed habits AND `currentStreak >= 3`. Actionable: "Mark Complete" (runs `CompleteHabitIntent`), "Remind in 30 min", "Dismiss".
2. **`achievementUnlock`** — immediate fire when `TelemetryService.achievementUnlocked()` is called. Title: "🏆 Achievement unlocked: <name>". Tap → deep link to Stats > Achievements.
3. **`lapsedReEngage`** — scheduled on every app close. Fires at day 2 / day 7 / day 14 inactive. Cancel on next open. Copy is different per duration: day 2 "Your garden misses you", day 7 "Rekindle your streak — it's still safe", day 14 "One tap to come back".
4. **`weeklyReviewReady`** — Sunday 7 PM local, informs the user the weekly review is ready.

Settings toggle row per category so iOS notification settings show granular controls.

Load skill: `/Users/ufuk/.agents/skills/push-notifications/SKILL.md` (or the retention group equivalent).

#### B1.2 Worker B — H5 widget interactivity + deep link + systemLarge + Lock Screen
**Files:** `TendrilWidget/TendrilWidget.swift`, `TendrilWidget/HabitProgressLiveActivity.swift`, `Tendril/Services/AppIntents.swift`, `Tendril/TendrilApp.swift`

- Add `.widgetURL(URL(string: "tendril://today"))` to widget view body; add `.widgetURL(URL(string: "tendril://habit/\(habit.id)"))` to individual habit rows where it makes sense.
- Wrap each habit row in `Button(intent: CompleteHabitIntent(habitID: habit.id.uuidString))` so iOS 17 can handle the intent in-place without opening the app.
- Add `systemLarge` family layout (today's 5 habits grid + streak pill + garden stage).
- Add Lock Screen families: `accessoryCircular` (progress gauge), `accessoryRectangular` (bar + next habit + streak), `accessoryInline` ("3 of 5 done today").
- Add `.onOpenURL { url in ... }` in `TendrilApp.swift` to route `tendril://today` and `tendril://habit/<id>` to the right view.
- Register URL scheme in project.yml / Info.plist: `CFBundleURLTypes` with scheme `tendril`.
- Placeholder widget: use `.redacted(reason: .placeholder)` for realistic layout (not hardcoded sample habits).

Load skills: `/Users/ufuk/.agents/skills/widgetkit/SKILL.md`, `/Users/ufuk/.agents/skills/app-intents/SKILL.md`.

#### B1.3 Worker C — H6 flat-view polish (MoodPicker + IconPicker)
**Files:** `Tendril/Views/Components/MoodPickerView.swift`, `Tendril/Views/Components/IconPickerView.swift`

Apply taste-soft principles from `/Users/ufuk/.agents/skills/taste-soft/SKILL.md`:
- Nested double-bezel enclosure (outer shell + inner core), concentric radii.
- Soft ambient shadow + inner highlight `shadow(insetBy:)`.
- Subtle gradient backdrop (from theme accent).
- Spring animation on selection.
- Scale-on-press micro-interaction.
- Haptic feedback via `FeedbackManager.pressHaptic()` on tap.
- Respect `accessibilityReduceMotion` — fall back to fade instead of spring.

Load skills: `/Users/ufuk/.agents/groups/ui-polish.md` + the 16 skills it lists.

#### B1.4 Worker D — H6 flat-view polish (Privacy + Terms + ProgramBrowser)
**Files:** `Tendril/Views/PrivacyPolicyView.swift`, `Tendril/Views/TermsOfUseView.swift`, `Tendril/Views/ProgramBrowserView.swift`

- Privacy + Terms: structured typography with section headers + underlines, numbered lists, inline fade-in on scroll (respect reduce motion), proper sheet presentation with pull-to-dismiss.
- ProgramBrowser: card-based grid with gradient cover art per program, "NEW" / "PRO" badges, spring animation on card tap, pro-gated programs properly marked.

Same skill loads as Worker C.

#### B1.5 Worker E — H7 fixed frames + iPad NavigationSplitView
**Files:** `Tendril/Views/Garden/GardenView.swift`, `Tendril/Views/Garden/GardenElements.swift`, `Tendril/Views/StatsView.swift`, `Tendril/Views/Components/CalendarHeatmapView.swift`, `Tendril/Views/Components/AchievementBadgeView.swift`, `Tendril/ContentView.swift`

- Replace fixed `.frame(width: 200, height: 200)` with `.frame(maxWidth: .infinity)` + `aspectRatio(1, contentMode: .fit)` where needed. Use `GeometryReader` only where no other option works.
- `ContentView`: detect `@Environment(\.horizontalSizeClass) == .regular` and render `NavigationSplitView` with TodayView as sidebar and Garden/Stats/Focus as detail column.
- Test simulators: iPad Pro 13", iPad Mini, iPhone SE (1st gen if in list, else 375pt simulator), iPhone 16 Pro Max.
- Use `ViewThatFits` for HStack → VStack fallback at accessibility sizes.

Load skills: `/Users/ufuk/.agents/skills/swiftui-pro/SKILL.md`.

#### B1.6 Converge
- `build_sim` (main + widget + watch).
- `test_sim`.
- `snapshot_ui` on iPhone 16 Pro Max (portrait), iPad Pro 13" (landscape split view), iPhone SE (compact layout).
- Lock Screen widget gallery manual verification in simulator.
- Commit series (atomic per worker):
  - `feat: multi-type push notifications (H4)`
  - `feat: interactive widget + deep link + systemLarge + lock screen families (H5)`
  - `feat: polish MoodPicker + IconPicker to premium (H6 part 1)`
  - `feat: polish legal + program browser views (H6 part 2)`
  - `feat: iPad NavigationSplitView + responsive layouts (H7)`
- **Gate G4:** interactive widget tap → habit marked complete in < 2s in-app. Deep link tap → opens TodayView or habit detail. Lock Screen widget renders. Flat-view grep check: each of 5 files has ≥ 3 of (shadow, gradient, spring, haptic). `.frame(width:.*height:)` count → < 50.

---

### Phase B2 — Growth loops (referrals, accountability viral, achievement share, lapsed re-engage)
**Tier:** C | **Subagents:** 1 scout + 3 parallel workers | **Depends on:** A4 (ReviewManager infra) | **Parallel with:** B1, C2

This phase lands audit §12 items 20, 24, 28, 10 (achievement share, also in §10 growth).

**Decision required before kick-off (pre-phase):**
- **Referral mechanism:** StoreKit Offer Codes (Apple-native, easy to track) vs custom invite codes stored in iCloud KVS (more flexible, more work). **Agent recommendation:** Offer Codes first, iCloud KVS as v2.1 if needed.
- **Accountability partner viral state:** does the feature exist or is it a placeholder? `AccountabilityView.swift` suggests partial implementation; subagent scout must verify.

#### B2.0 Scout pass
- Read `AccountabilityView.swift`, `AccountabilityPartner.swift` model, any partner-related service.
- Report whether the feature is shipped-functional, WIP, or placeholder.
- Recommend: (a) ship + add invite flow, or (b) feature-flag off and add placeholder-coming-soon copy, or (c) remove completely from v2.0.0 and re-plan for later.

#### B2.1 Worker A — Referral system via StoreKit Offer Codes
- Configure "Refer a friend" offer in ASC (subscription offer, 14-day free trial extension).
- Build in-app invite sheet: generate offer code per user (via ASC Offer Code API), share via `ShareLink` with template text.
- On redemption detection (via `SubscriptionManager` transaction listener), reward the REFERRER with 14 days Pro extension.
- Track via TelemetryService.
- Load skills: `/Users/ufuk/.agents/groups/monetize.md` + the 9 skills it lists, specifically offer-code skills.

#### B2.2 Worker B — Achievement share + Streak share with deep link
- Extend `StreakShareCard.swift` to produce a rendered image with an embedded App Store deep link in the share text.
- Add "Share Achievement" button to `AchievementBadgeView.swift` context menu.
- Use `ShareLink` with a custom transferable image + subject line "I just unlocked X on Tendril" + URL to App Store Tendril listing.
- Ensure the rendered image is 1080×1920 (Instagram Story) by default, with alternate 1080×1080 (Post) and 1920×1080 (Landscape).
- Load skills: `/Users/ufuk/.agents/skills/swiftui-pro/SKILL.md`, `/Users/ufuk/.agents/skills/social-share/SKILL.md` if present.

#### B2.3 Worker C — Lapsed user re-engagement hooks
- Already partially in Phase B1.1 (H4 lapsedReEngage notification category). Worker C adds the app-side plumbing:
  - Persistent `tendril.lastActiveDate` in UserDefaults or SwiftData.
  - On `scenePhase == .background`, schedule the 3 lapsed notifications (day 2, 7, 14) with proper identifiers.
  - On `scenePhase == .active`, cancel the pending lapsed notifications.
  - Dedicated "welcome back" flow when user returns after 7+ days: show TipKit tip "Pick up where you left off" + skip the daily reminder for 24h to avoid spam.
- Load skills: overlaps with B1.1; re-use push-notifications skill.

#### B2.4 Converge
- `build_sim`, `test_sim`.
- Manual smoke: set simulator date ahead by 3 days, relaunch app → lapsed notification fires.
- Commit: `feat: growth loops — referrals, achievement share, lapsed re-engage (B2)`
- **Gate G5a:** at least 1 offer code tested in sandbox. Achievement share sheet renders proper image. Lapsed notification scheduler passes unit test (see C2).

---

### Phase B3 — Calendar-driven marketing (in-app events + featuring pipeline)
**Tier:** B | **Subagents:** 0 (agent solo — planning + ASC configuration) | **Depends on:** D2 (description/subtitle finalized) | **Parallel with:** D4, D5, E2

Lands audit §12 items 21, 23 + §10 events + §10 featuring nomination.

#### B3.1 In-App Events — plan + create
- Design 3 launch events for v2.0.0 era:
  1. **Spring Growth Challenge** (April 15 – May 15, 2026) — challenge, badge "growth", image 1920×1080, deep link `tendril://event/spring-growth`.
  2. **Apple Health Week** (May 20 – May 26) — feature highlight, badge "newseason", image 1920×1080, deep link `tendril://event/apple-health`.
  3. **Garden Milestone** (on-demand, triggered when user hits 30-day streak) — special event, badge "milestone".
- Load skill: `/Users/ufuk/.agents/skills/generators/in-app-events/SKILL.md`.
- Draft all event metadata (names, short desc, long desc, badge types, image specs, deep links).
- Create via `asc` (or ASC web if CLI gaps) after user approval of copy.

#### B3.2 Featuring nomination pitch
- Load skill: `/Users/ufuk/.agents/skills/generators/featuring-nomination/SKILL.md`.
- Draft pitch: angle "Privacy-first wellness in a gamified market — Tendril's zen garden is mindfulness in a shelf full of pets and levels".
- Highlights: v2.0.0 launch, zen garden visual metaphor, Apple Health auto-tracking, privacy-first (no account), world-class accessibility.
- Run `asc nominations create --app 6760949423 --name "Tendril Habits v2.0.0 — Mindful Growth" --type APP_UPDATE --description "<pitch>"` after submission is accepted.

**Deliverable:** 3 IAE drafts ready to create, nomination pitch drafted.

---

### Phase B4 — Lovability (Metal particles, GardenView parallax, weekly digest, time-bound Live Activity)
**Tier:** D | **Subagents:** 4 parallel workers | **Depends on:** A3 (a11y done) | **Parallel with:** B2, C3

Audit §12 items 19, 25, 27, 29. These are the "oomph" features that move Tendril from "good" to "lovable".

**Decision required before kick-off:** Metal particles is ambitious and can be scoped. Agent's default is to implement with SwiftUI's `Canvas` + `TimelineView` (easier, still looks great) instead of raw Metal. User can override if they want Metal specifically.

#### B4.1 Worker A — GardenView ambient animation + parallax
- `Tendril/Views/Garden/GardenView.swift`, `GardenElements.swift`
- Subtle parallax on scroll (garden background moves at different rate than foreground plants).
- Ambient animation: wind sway on plants (low-intensity spring animation cycling slowly), butterflies / petals flying across at random intervals (max 1 every 15s to avoid distraction), soft particle glow on fully-bloomed garden.
- Respect `accessibilityReduceMotion`: fall back to static with subtle fade-in only.
- Load skills: `/Users/ufuk/.agents/skills/swiftui-animation-patterns/SKILL.md` (or equivalent).

#### B4.2 Worker B — Bloom celebration effect (Canvas + TimelineView)
- New file `Tendril/Views/Components/BloomEffect.swift`
- SwiftUI `Canvas` + `TimelineView(.animation)` for particle-like petals flowing upward from the point where the user completed their final habit of the day.
- Triggered from `TodayView.allDoneHaptic()` with a 2-second overlay that auto-dismisses.
- Respects reduce motion.
- Color-match the current theme accent.
- NOT Metal — pure SwiftUI. Agent notes the option for Metal in v2.1 if performance is insufficient (unlikely at this complexity).

#### B4.3 Worker C — Weekly digest (on-device push)
- Audit §12 item 25. Originally described as "email digest" but email infrastructure is out of scope. Reframe as on-device weekly digest: a notification delivered Sunday 7 PM that summarizes the week (already covered by B1.1 `weeklyReviewReady`) PLUS opens a dedicated WeeklyDigestView with a richer visual than WeeklyReviewView.
- **Wait — this overlaps with existing WeeklyReviewView.** The existing WeeklyReviewView IS the weekly digest. Audit §12 item 25 was a misread. Worker C instead adds: **Year-in-Review** end-of-year experience (Dec 20 – Jan 5) that renders the full year's garden growth as a scroll-through animated story.
- Load skill: `/Users/ufuk/.agents/skills/swiftui-pro/SKILL.md`.

#### B4.4 Worker D — Time-bound Live Activity scoping
- Audit §12 item 27. Current Live Activity runs for ALL habits; audit recommends scoping to time-bound habits only (meditation, workout, reading timer).
- Modify `LiveActivityManager.swift`: only start an activity when a habit has a timer, a duration, or is time-bound (tag-based: e.g. `habit.isTimeBound`).
- Add a `isTimeBound: Bool` field to `Habit.swift` SwiftData model (this is a SCHEMA CHANGE — see SwiftData migration plan in C1).
- For non-time-bound habits, keep the widget + push notification flow but don't start a Live Activity.

#### B4.5 Converge
- `build_sim`, `test_sim`, `build_run_sim`.
- Manual: complete all habits → bloom effect fires, auto-dismisses in 2s.
- Commit: `feat: lovability — garden ambient, bloom effect, year-in-review, scoped live activity (B4)`
- **Gate G5b:** bloom effect runs at 60fps on iPhone 16 Pro Max, drops to 30fps gracefully on iPhone SE, respects reduce motion.

---

### Phase B5 — Watch deepening (Digital Crown, complication timeline, watch-first workflows)
**Tier:** C | **Subagents:** 2 parallel workers | **Depends on:** A1 | **Parallel with:** B4

Audit §12 item 26 + additional watch improvements from audit §7.6.

#### B5.1 Worker A — Digital Crown scroll + haptic
- `TendrilWatch/WatchTodayView.swift`
- Use `.digitalCrownRotation(_:)` for the habit list scroll.
- Haptic feedback on crown detent.
- Add long-press gesture on habit row for "Undo complete".

#### B5.2 Worker B — Complication timeline + better error logging
- `TendrilWatch/WatchComplication.swift`
- Pre-populate 6-entry timeline (now + next 5 refreshes) so the complication is always fresh.
- Replace silent `(0, 0)` fallback with `os.Logger(subsystem: "com.ufuk.tendril", category: "watch.complication")` error log.
- Add explicit CloudKit container entitlement to `TendrilWatch.entitlements` if missing.
- Verify iCloud sync between iPhone and Watch with a manual test (edit on iPhone, see change on Watch within 30s).

#### B5.3 Converge
- `build_sim` watch scheme.
- Manual test in watchOS simulator.
- Commit: `feat: watch deepening — crown scroll, complication timeline, cloudkit sync (B5)`
- **Gate G5c:** watch complication refreshes with real data, crown scroll feels native, undo gesture works.

---

## Track C — Quality hardening

### Phase C1 — Architecture polish (TimeBlock enum, SwiftData versioning, os.Logger, MVVM)
**Tier:** C | **Subagents:** 3 parallel workers | **Depends on:** A1 | **Parallel with:** A2, A3, A4, B1

**Skill loads:** `/Users/ufuk/.agents/skills/swiftdata-pro/SKILL.md`, `/Users/ufuk/.agents/skills/swift-language/SKILL.md`, `/Users/ufuk/.agents/groups/data.md`.

#### C1.1 Worker A — TimeBlock enum + Habit model cleanup
- `Tendril/Models/Habit.swift`
- Replace `timeBlock: String = "anytime"` with:
  ```swift
  enum TimeBlock: String, Codable, CaseIterable { case morning, afternoon, evening, anytime }
  ```
- Update all call sites to use the enum.
- Migration via SwiftData: coexist the old `String` field with the new `TimeBlock` for one schema version, write a lightweight migration.

#### C1.2 Worker B — SwiftData VersionedSchema + migration plan
- Create `Tendril/Models/SchemaV1.swift` and `SchemaV2.swift`:
  - `enum SchemaV1: VersionedSchema` (current state)
  - `enum SchemaV2: VersionedSchema` (with TimeBlock enum, isTimeBound field from B4.4, any other schema changes landing in v2.0.0)
- Create `enum TendrilMigrationPlan: SchemaMigrationPlan` with lightweight migrations between V1 → V2.
- Wire into `ModelContainer` init in `TendrilApp.swift`.
- Load skill: `/Users/ufuk/.agents/skills/swiftdata-pro/SKILL.md`.

#### C1.3 Worker C — os.Logger migration + print() cleanup
- `rg "print\(" --type swift` → 8 call sites in HealthKitManager, SubscriptionManager, SoundManager.
- Worker A already fixed HealthKitManager in Phase A3.4. Worker C handles the remaining 3:
  - `SubscriptionManager.swift`: 1 print → `Logger(subsystem: "com.ufuk.tendril", category: "subscription").error("…")`
  - `SoundManager.swift`: 2 prints → `Logger(... category: "sound").debug("…")`
- Add a central `Tendril/Services/Logging.swift` file with `static let subscription = Logger(...)` etc for consistency.
- Also add os.Logger guards to all future print-like debug lines (code review checklist item).

#### C1.4 MVVM extraction — DEFERRED
Audit §7 noted: "pattern is MV, not MVVM. No ViewModels; business logic in singletons". Extracting to MVVM now would touch every View and is a major refactor — the testability benefit can be achieved more cheaply by adding unit tests to the existing service singletons (C2 below) + dependency-injecting the manager objects at the call site. **Decision: do NOT refactor to MVVM in this release.** Worker C1 does NOT touch architecture pattern. (If the user wants MVVM, it's a separate plan after v2.0.0.)

#### C1.5 Converge
- `build_sim`, `test_sim`.
- Launch the app on a simulator pre-seeded with v1.1.0 SwiftData → verify schema migration to V2 succeeds without data loss.
- Commit: `refactor: timeblock enum + swiftdata versioned schema + os.logger cleanup (C1)`
- **Gate G6:** `rg "print\(" --type swift | rg -v "test|Test|Preview|#if DEBUG"` → 0. Schema migration test passes.

---

### Phase C2 — Testing (unit + UI + snapshot)
**Tier:** C | **Subagents:** 3 parallel workers | **Depends on:** C1 (stable architecture) | **Parallel with:** B1 (after A3)

**Skill loads:** `/Users/ufuk/.agents/skills/swift-testing-pro/SKILL.md`, `/Users/ufuk/.agents/skills/testing/SKILL.md`.

#### C2.0 Pre-work — add unit test target
- `project.yml`: add `TendrilTests` target (type `bundle.unit-test`, Swift 6.0, strict concurrency).
- Regenerate project with `xcodegen generate`.
- Verify `build_sim` still works.

#### C2.1 Worker A — Unit tests for services
- `TendrilTests/StreakCalculatorTests.swift`: streak increments, streak breaks, streak freeze behavior, edge cases (midnight rollover, time zone change).
- `TendrilTests/GardenCalculatorTests.swift`: garden stage transitions at all thresholds.
- `TendrilTests/ReviewManagerTests.swift`: gate logic (action count, days-since-first-launch, already-prompted-this-version).
- `TendrilTests/SubscriptionManagerTests.swift`: isPremium gate evaluation, restore flow (mocked StoreKit), entitlement caching.
- Use Swift Testing `#expect` macros. Skills insist on Swift Testing, not XCTest.

#### C2.2 Worker B — UI tests for critical flows
- `TendrilScreenshots/FlowTests.swift` (new file inside existing UI test target):
  - Onboarding flow happy path (4 pages → first habit → success)
  - Paywall tap → displays → dismiss
  - Restore purchases → button fires
  - Complete a habit → UI updates → haptic fires
  - Weekly review → opens → back
- Use `XCUIApplication` + assertions on accessibility labels (which is why Phase A3 a11y labels matter — tests depend on them).

#### C2.3 Worker C — Snapshot tests for visual regressions
- Add `swift-snapshot-testing` SPM dependency to `project.yml`.
- `TendrilTests/SnapshotTests.swift`:
  - PaywallView light + dark + accessibility xxxLarge
  - OnboardingView page 1 + 2 + 3 + 4
  - TodayView empty state + 3 habits + all-done celebration
  - GardenView at each stage (Seed, Sprout, Flourish, Bloom, Radiant)
- Baseline snapshots committed to git. CI pipeline (E1) rejects PRs that diff the snapshots without intention.

#### C2.4 Converge
- `test_sim` runs all three test suites. All green.
- Coverage report: `get_coverage_report`. Target: services ≥ 70%, views ≥ 40%.
- Commit: `test: unit + ui + snapshot baseline for v2.0.0 (C2)`
- **Gate G7a:** test suite green, coverage target met.

---

### Phase C3 — Performance (Instruments, launch, memory, energy, Periphery, binary size)
**Tier:** C | **Subagents:** 2 parallel workers | **Depends on:** B1 + B4 (features in place to measure) | **Parallel with:** B5

**Skill loads:** `/Users/ufuk/.agents/skills/debugging-instruments/SKILL.md`.

#### C3.1 Worker A — Instruments runs + benchmarks
- Launch time: `build_run_sim` on iPhone 16 Pro Max + iPhone SE simulator. Add a signpost at `TendrilApp.init()` and another at first TodayView render. Target: < 2s cold launch.
- Memory: Allocations Instrument — target < 100 MB at steady state with 10 habits + widget running.
- Energy: Energy Log — target LOW-MEDIUM on iPhone SE with Live Activity + push scheduled.
- FPS: Core Animation Instrument — GardenView ambient animation holds 60fps on recent devices.
- Write a benchmark report to `.asc/perf-report-v2.0.0.md`.

#### C3.2 Worker B — Periphery dead code + binary size
- `periphery scan --quiet --format json` → list unused types, methods, properties.
- Categorize: (a) safely removable, (b) public API intentional, (c) retained for SwiftData codegen.
- Remove (a) items.
- Binary size: `sips` + `xcrun actool --warnings` for asset catalog; check `DerivedData` for the Release-built .app file size. Target: < 30 MB download size.
- If larger, audit `Assets.xcassets` for unused images (IconPickerView icon set, theme backgrounds).

#### C3.3 Converge
- `build_sim` Release.
- Commit: `perf: instruments baseline + dead code removal + binary size under 30mb (C3)`
- **Gate G7b:** benchmarks meet targets or documented exceptions with rationale.

---

### Phase C4 — Security pass (ATS, Keychain, privacy manifest deep audit)
**Tier:** B | **Subagents:** 1 scout | **Depends on:** A2 (C5 privacy manifest baseline) | **Parallel with:** C3

**Skill loads:** `/Users/ufuk/.agents/groups/security.md` + the 4 skills it lists, `/Users/ufuk/.agents/skills/ios-security/SKILL.md`.

#### C4.0 Scout pass
- ATS: inspect `Info.plist` / project.yml for any `NSAppTransportSecurity` exceptions. There should be none for an HTTPS-only app.
- Keychain: does Tendril store anything in Keychain? (Search `import Security` + `SecItemAdd`). If yes, verify accessibility class (`kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`).
- Privacy manifest: deep dive — every `NSPrivacyAccessedAPICategory*` that applies to Tendril's actual code. UserDefaults (already there), FileTimestamp (already there), and potentially SystemBootTime / DiskSpace / ActiveKeyboards depending on what the code does.
- TelemetryDeck: confirm auto-merge of its SPM-bundled PrivacyInfo.
- UserDefaults: flag any sensitive data stored in UserDefaults that should be in Keychain.
- Report: gap list.

#### C4.1 Worker — apply fixes
- Add any missing privacy reasons.
- Move any sensitive UserDefaults entries to Keychain.
- Verify data protection class: `NSFileProtectionCompleteUntilFirstUserAuthentication` is default for iOS 17 apps; confirm no exceptions.
- Verify all network calls (if any) use HTTPS; ATS fully enforced.
- Commit: `fix: security pass — ats, keychain, privacy manifest deep audit (C4)`
- **Gate G7c:** no ATS exceptions, no sensitive data in UserDefaults, privacy manifest matches actual code behavior.

---

## Track D — ASO + Go-to-market

### Phase D1 — Metadata baseline pull + offline audit
**Tier:** B | **Subagents:** 0 | **Depends on:** A1 | **Parallel with:** everything

- `asc metadata pull --app 6760949423 --version 2.0.0 --dir ./metadata`
- Load skill: `/Users/ufuk/.agents/skills/asc-aso-audit/SKILL.md`
- Run Phase 1 offline audit: keyword waste, underutilized fields, missing fields, cross-field duplication.
- Write findings to `.asc/aso-audit-v2.0.0.md`.

---

### Phase D2 — Subtitle + keywords + description rewrite
**Tier:** B | **Subagents:** 0 | **Depends on:** D1 | **Blocks:** B3, D3, D4, F3

Apply audit §8 recommendations:
- **Subtitle:** `Habit Streaks & Mindful Garden` (30/30)
- **Keywords:** `habit tracker,streaks,wellness,health goals,zen,mindfulness,Apple Health,self-care,meditation,mood` (100/100)
- **Description fold-above:** new benefit-first hook per audit §8.4
- **Promotional text:** rotating seasonal hook (April = Spring Growth Challenge tie-in)
- **What's New:** v2.0.0 — pick 3 flagship: "In-App Review & Tips", "Interactive Widgets + iPad Split View", "Multi-type push + Growth Loops"

Load skills: `/Users/ufuk/.agents/groups/aso.md` + the 11 skills it lists. Specifically `marketing-copywriting` and `appstore-keyword-optimizer`.

User reviews the rewritten copy before push. Agent presents it in chat.

`asc metadata validate --dir ./metadata` then push (dry-run first, then real).

---

### Phase D3 — In-App Events setup
Covered in Phase B3.1 because it needs description + subtitle finalized first. Phase D3 is a cross-reference; execution happens under B3.

---

### Phase D4 — Custom Product Pages (2 audience splits)
**Tier:** B | **Subagents:** 0 | **Depends on:** D2, F2 (screenshots captured) | **Parallel with:** B3, E2

Audit §12 item 22. Two pages:

#### Page 1 — "For Privacy-Conscious Users"
- Subtitle variant: "Private Habit Tracker, No Account Needed"
- Screenshots emphasize: no account required, data on-device, no tracking
- Copy: "Your data never leaves your phone. No email, no account, no ads."
- Metadata skill: `/Users/ufuk/.agents/skills/generators/custom-product-pages/SKILL.md` (lazy load)

#### Page 2 — "For Health Enthusiasts"
- Subtitle variant: "Auto-track Health Habits with Apple Health"
- Screenshots emphasize: Apple Health auto-tracking, steps/water/exercise flowing in, wellness dashboard
- Copy: "Let Apple Health complete your habits for you. Steps, water, exercise — all automatic."

Create via `asc product-pages create` after screenshots (F2) are captured and framed for both variants.

---

### Phase D5 — Featuring nomination pitch
Covered in Phase B3.2. Cross-reference.

---

### Phase D6 — Screenshot plan update (v2.0.0 edition)
**Tier:** B | **Subagents:** 0 | **Depends on:** F1 (QG 12/12 ✅ required)

Audit §9 had 6 screenshots. v2.0.0 scope adds interactive widget + iPad split view + year-in-review. Updated plan → 7 screenshots (or 10 if user wants a more exhaustive shelf).

Updated screenshot list:
1. HERO — Today view + garden at Sprout stage (same as audit §9 #1)
2. GARDEN PROGRESSION — Seedling → Radiant split (same as audit §9 #2)
3. APPLE HEALTH AUTO-TRACKING (same as audit §9 #3)
4. WEEKLY REVIEW dashboard (same as audit §9 #4)
5. STREAK + FREEZE PROTECTION (same as audit §9 #5)
6. **INTERACTIVE WIDGET + LIVE ACTIVITY + LOCK SCREEN** (evolved from audit §9 #6 — now showcases all 3 ambient surfaces)
7. **iPad SPLIT VIEW** (NEW — showcases v2.0.0 iPad NavigationSplitView, landscape)

Optional:
- #8 PAYWALL conversion closer (only if the 7-set underperforms)
- Dark mode variant of the whole set (optional, light default)

Screenshot capture happens in Phase F2 after QG ✅.

---

## Track E — Operations

### Phase E1 — CI/CD (GitHub Actions + asc-workflow)
**Tier:** C | **Subagents:** 0 | **Depends on:** C2 (tests to run) | **Parallel with:** D1, D2

**Skills to load:** `/Users/ufuk/.agents/skills/github-workflows/SKILL.md` (lazy load per CLAUDE.md `## 🔄 CI/CD Notu`), `/Users/ufuk/.agents/skills/asc-workflow/SKILL.md`.

Create:
- `.github/workflows/ci.yml`:
  - Trigger: PR + push to main
  - Steps: checkout → xcodegen → `build_sim` → `test_sim` → `swiftlint --strict` → `swiftformat --lint` → upload coverage artifact
- `.asc/workflow.json`:
  - Multi-step pipeline: `validate → build → test → upload → publish → nominate`
  - Trigger: manual via `asc workflow run` or via GitHub release tag

`.swiftlint.yml` already implied by CLAUDE.md CLI tools — confirm it exists; create if missing.
`.swiftformat` config — confirm and create if missing.

Add pre-commit hook for gitleaks, private-key detection, large-file check (already in place per audit §C-Config). Verify.

Commit: `chore: ci/cd pipeline — github actions + asc workflow (E1)`

---

### Phase E2 — TelemetryDeck dashboards + alerts
**Tier:** B | **Subagents:** 0 | **Depends on:** A1 | **Parallel with:** most things

- Configure TelemetryDeck dashboards for Tendril:
  - Daily Active Users (DAU)
  - D1 / D7 / D30 retention
  - Paywall view → purchase funnel
  - Crash-free rate
  - Launch time p50 / p95
  - Habit completion event frequency
- Set alerts: crash-free rate < 99.5%, DAU drop > 20% day-over-day, paywall conversion drop > 10% week-over-week.
- Document dashboard URLs in `~/.agents/app-profiles/tendril.md`.

**Output:** dashboard URLs saved, alert thresholds configured.

---

### Phase E3 — Review response templates (pre-drafts)
**Tier:** B | **Subagents:** 0 | **Depends on:** nothing | **Parallel with:** most things

Load skill: `/Users/ufuk/.agents/skills/appstore-review-response-writer/SKILL.md`.

Pre-draft A.C.T. (Acknowledge → Connect → Take action) response templates for the most likely negative patterns:
1. "App crashes" — acknowledge crash, ask for device + iOS version, commit to next patch
2. "Subscription unclear" — acknowledge, clarify free tier + trial, thank for feedback
3. "Missing feature X" — acknowledge, note for backlog, offer workaround if any
4. "Sync issues on watch" — acknowledge, ask for diagnostic, commit to investigation
5. "Notification spam" — acknowledge, point to granular toggles, confirm new multi-type system

Save to `.asc/review-templates.md`. When reviews start arriving, agent uses these as baselines customized per review.

---

### Phase E4 — Crash symbolication / dSYM pipeline
**Tier:** B | **Subagents:** 0 | **Depends on:** E1 (CI to run the pipeline) | **Parallel with:** nothing

- Enable automatic dSYM upload to TelemetryDeck (or App Store Connect → Analytics → Crashes).
- Add a CI step to upload the dSYM on every archive build.
- Verify symbolicated crashes appear correctly in TelemetryDeck / ASC crash logs.

---

## Track F — Submit

### Phase F1 — QG 12/12 world-class run
**Tier:** C | **Subagents:** 0 (agent runs grep + command checks directly) | **Depends on:** ALL A + B + C + E phases complete

Runs the full 12-question QG checklist from `/Users/ufuk/.agents/groups/quality-gate.md`. For each question:
1. Evidence check — grep count, command output, code reference.
2. ✅ / ❌ verdict.
3. Re-evaluate every ✅ for the **world-class bar** per CLAUDE.md `QG ✅ ≠ World-Class` rule. Any ✅ that is merely "passing" and not best-in-class gets looped back to the relevant phase.
4. Loop-back max 3 times per question; then halt and escalate.

**Deliverable:** `.asc/qg-report-v2.0.0.md` — detailed table with evidence column, then a short "world-class gap" column per question. If any gap, the report ends with a loop-back instruction.

**Gate G8:** 12/12 ✅★ (world-class) OR documented justified exceptions with user explicit approval.

---

### Phase F2 — Screenshot capture handoff
**Tier:** B | **Subagents:** 0 (agent preps, user captures) | **Depends on:** F1 pass

Per CLAUDE.md screenshot workflow hybrid:

1. Agent presents §D6 updated screenshot plan (7 shots, captions, A/B alternatives) to user.
2. Agent asks: "📸 Screenshot zamanı — QG 12/12 ✅★. Onay veriyor musun?"
3. On yes:
   - Boot iPhone 16 Pro Max simulator + iPad Pro 13" simulator.
   - Install v2.0.0 Release build on both.
   - Seed DemoDataGenerator with the exact state per screenshot (3 habits 2 completed for #1, 60-day streak state for #5, garden at Flourishing for #2, etc.).
   - Report: "Simulators hazır. Screenshot alabilirsin."
4. User captures raw screenshots (manual).
5. User frames them in the tool of their choice.
6. User uploads to ASC manually.
7. User says "upload ettim" → F3 begins.

Screenshot state transitions per CLAUDE.md recovery:
NONE → PLAN_READY → SIMULATORS_READY → WAITING_UPLOAD → COMPLETED

**Agent NEVER uploads screenshots. CLAUDE.md rule.**

---

### Phase F3 — Metadata push
**Tier:** B | **Subagents:** 0 | **Depends on:** F2 COMPLETED

- `asc metadata validate --dir ./metadata` → 0 errors.
- `asc metadata push --app 6760949423 --version 2.0.0 --dir ./metadata --dry-run` → review preview.
- `asc metadata push --app 6760949423 --version 2.0.0 --dir ./metadata` → real push.
- User reviews What's New + description one last time before the real push.

---

### Phase F4 — Build → Validate → Publish → Nominate → Watch
**Tier:** C | **Subagents:** 0 | **Depends on:** F3

1. Archive via `xcodebuild -scheme Tendril archive -archivePath ... -destination generic/platform=iOS`.
2. Export IPA via `ExportOptions.plist`.
3. Upload: `asc builds upload --app 6760949423 --ipa <path>`.
4. Wait for processing: poll `asc builds list` until `processingState = VALID`. (Agent does NOT sleep — agent will check on a periodic basis when instructed or when the user resumes.)
5. **Final `asc validate --strict`** → MUST be 0 errors, 0 warnings. Any residual warning halts here.
6. Submit: `asc publish appstore --app 6760949423 --ipa <path> --version 2.0.0 --submit --confirm`.
7. Create featuring nomination: `asc nominations create --app 6760949423 --name "Tendril Habits v2.0.0 — Mindful Growth" --type APP_UPDATE --description "<pitch from B3.2>"`.
8. Watch: `asc status --app 6760949423 --watch` (agent monitors, no polling outside monitor tool).
9. Update `~/.agents/app-profiles/tendril.md` with v2.0.0 submission record.
10. Update `~/.agents/recovery/last-session.md`.
11. Commit: `chore: v2.0.0 submitted (F4)`
12. Git tag: `git tag -a v2.0.0 -m "Release 2.0.0 — Full world-class refresh"`

**Gate G9:** submission state transitions to `WAITING_FOR_REVIEW`.

---

## Parallelization Timeline

```
time →
═════════════════════════════════════════════════════════════════════════
A1  ■■■       (pre-flight)
───────┬─────────────────────────────────────────────────────────────────
       │
A2     ├──■■■■■──                           (submit blockers)
A3     ├──■■■■■■■■■■                        (a11y baseline)
A4     ├──■■■■■■                            (retention core)
B1     │           ■■■■■■■■■■■              (engagement)
B2     │           ■■■■■■■                  (growth loops)
B3     │                      ■■■            (calendar)
B4     │           ■■■■■■■■                  (lovability)
B5     │           ■■■■■                     (watch)
C1     ├──■■■■■■                            (architecture)
C2     │      ■■■■■■■                       (testing)
C3     │                ■■■■■                (performance)
C4     │                ■■■                  (security)
D1     ├──■■                                (metadata pull)
D2     │   ■■■                               (rewrite)
D4     │                         ■■          (CPPs — needs screenshots)
E1     │      ■■■■                          (ci/cd)
E2     ├──■■                                (dashboards)
E3     ├──■                                 (review templates)
E4     │            ■■                       (dsym)
───────────────────────────────────────────────────┬─────────────────────
                                                   │
F1                                                 ■■■■■  (QG)
F2                                                       ■■■■  (screenshots)
F3                                                            ■■ (metadata)
F4                                                              ■■■■ (submit)
═════════════════════════════════════════════════════════════════════════
```

Tracks A (after A1) + B + C + D + E run in parallel until they all converge at Track F. Peak parallelism ~6–8 concurrent subagent workers (context-budget limited).

---

## Verification Gates (cannot skip)

| Gate | Trigger | Condition | Blocks |
|---|---|---|---|
| G1 | After A1 | All targets build, v2.0.0 slot exists, email moved, app profile exists | Starting A2–E4 |
| G2 | After A2 | `asc validate --strict` 0 errors + 0 blocking warnings | F1 |
| G3a | After A3 | Hardcoded font drop, 0 `@unchecked Sendable`, 0 strict-concurrency warnings | B1 parallel-depends |
| G3b | After A4 | ≥ 3 review call sites + ≥ 6 tip integrations | F1 |
| G4 | After B1 | Interactive widget works, deep link works, flat views polished, fixed frames < 50 | F1 |
| G5a | After B2 | Offer code sandbox test, achievement share renders, lapsed scheduler tested | F1 |
| G5b | After B4 | Bloom effect 60fps on 16 Pro Max, respects reduce motion | F1 |
| G5c | After B5 | Watch complication timeline 6 entries, crown scroll works | F1 |
| G6 | After C1 | 0 `print(` in production, SwiftData V1→V2 migration works | C2 |
| G7a | After C2 | Tests green, coverage service ≥ 70% view ≥ 40% | F1 |
| G7b | After C3 | Launch < 2s, memory < 100MB, binary < 30MB | F1 |
| G7c | After C4 | No ATS exceptions, Keychain correct, privacy manifest matches code | F1 |
| G8 | After F1 | **QG 12/12 ✅★ world-class bar** | F2 |
| G9 | After F4 | Submission `WAITING_FOR_REVIEW` | Done |

Any gate failure → loop back to the nearest relevant phase. Max 3 retries per gate. Fourth failure → halt + escalate.

---

## Risk Register (expanded)

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Rejecting v1.1.0 is destructive | M | M | Explicit user confirm before `asc versions reject --confirm` |
| Parallel A3 workers overlap on `Views/Components/` files | M | M | Scout pass assigns file ownership; no file in two scopes |
| B1 interactive widget URL scheme conflicts | L | M | Verify no `CFBundleURLTypes` entry exists; add if missing |
| B4 bloom effect tanks SE performance | L | M | C3 benchmark gate measures FPS; fall back to static if < 30fps |
| C1 SwiftData migration fails on existing users | M | H | C2 test migration with seeded v1.1.0 database; rollback plan |
| C2 tests break on CI due to simulator variance | M | L | E1 CI pins simulator + iOS version |
| D2 metadata push fails on non-obvious validation | M | L | Dry-run first; resolve errors before real push |
| IAP Lifetime metadata cannot be fixed via CLI, requires ASC web | M | L | Document manual step; user handles |
| B2 referral offer code flow sandbox-only in App Review | M | L | Apple reviews referral flows; keep the logic simple and well-labeled |
| E1 CI runs slow due to snapshot tests | L | L | Tag snapshot tests as `@Test(.tags(.snapshot))` and skip in PR runs; run only on `main` |
| Parallel worker context exhaustion (16+ concurrent) | M | M | Rate-limit: run max 6 workers per batch; next batch starts after convergence |
| F1 QG loop-back cycles endlessly | L | H | Max 3 retries per question; fourth failure halts and asks user |
| User has no working Figma alternative for screenshot framing | L | L | CLAUDE.md notes Figma is off; user uses their alternative tool or raw screenshots |

---

## Out of Scope (explicitly deferred)

Documented so the user doesn't expect these in v2.0.0:

- **Localization to additional languages** — en-US only. Adding de, ja, ko, pt-BR, fr is a separate plan.
- **MVVM refactor** — Phase C1.4 explicitly defers this. Testability is achieved through service unit tests instead.
- **Metal-based particle effects** — Phase B4.2 uses SwiftUI Canvas instead; Metal is v2.1+ if perf demands it.
- **Server-side infrastructure** — Tendril is privacy-first local-only. No backend, no email digests, no sync service beyond CloudKit.
- **Sign in with Apple** — not required (no account model). Not adding.
- **Tab bar redesign** — ContentView navigation structure stays; only iPad NavigationSplitView is added in H7.
- **In-app messaging (Customer.io style)** — Tendril uses local notifications only; no third-party messaging SDK.

---

## Decisions Required Before Kick-Off

The agent will not begin Phase A1 until the user confirms these:

| # | Decision | Default | Options |
|---|---|---|---|
| 1 | Reject v1.1.0 + ship v2.0.0 (Path A) | ✅ A | B (release v1.1.0 first then hotfix), C (release v1.1.0 then v2.0.0) |
| 2 | Version number | v2.0.0 | v1.2.0 if user prefers conservative numbering |
| 3 | Fastlane email → env var migration | ✅ yes | keep as-is |
| 4 | Subscription promotional image source | Gemini (per CLAUDE.md icon rule) | PaywallView gradient reuse |
| 5 | Lifetime IAP review screenshot | User-provided | Agent simulator capture draft |
| 6 | Accountability partner feature state | Scout decides in B2.0 | User pre-declares: ship / feature-flag off / remove |
| 7 | Referral mechanism | StoreKit Offer Codes | Custom invite codes in iCloud KVS |
| 8 | Bloom effect implementation | SwiftUI Canvas + TimelineView | Raw Metal shader (more work) |
| 9 | Dark Mode screenshot set | Skip (light only) | Include (doubles user framing work) |
| 10 | B5 Watch scope | Ship D-crown + timeline + CloudKit verify | Minimal (skip Watch improvements, keep audit B) |
| 11 | CI/CD target | GitHub Actions (skill path already known) | Xcode Cloud (not planned here) |
| 12 | Snapshot tests via `swift-snapshot-testing` SPM dep | ✅ yes | Skip snapshot tests (reduces C2 coverage) |
| 13 | Year-in-Review feature (B4.3 reframe) | ✅ include | Skip (defer to v2.1) |
| 14 | Time-bound Live Activity scoping + `isTimeBound` schema change | ✅ include | Skip (keeps current behavior) |

The agent will ask each question in the ANALYZE → RECOMMEND → RISK → ALTERNATIVE format at kick-off. User answers lock the plan; execution follows.

---

## Deliverables (at end of plan)

**Code:**
- v2.0.0 source tree with every audit item (C1–C7, H1–H8) + every Tier-3 item (20–29 from audit §12) fixed or implemented.
- Unit test target (new).
- Snapshot test baselines.
- UI test suite covering critical flows.
- CI pipeline (`.github/workflows/ci.yml`).
- ASC workflow (`.asc/workflow.json`).
- SwiftData V1 → V2 schema migration.
- SwiftLint + SwiftFormat config in root.
- Pre-commit hooks active.

**ASC:**
- v2.0.0 submitted + metadata + IAP metadata complete + subscription promo images uploaded.
- Featuring nomination created.
- 2 Custom Product Pages created.
- 3 In-App Events scheduled.
- Review in flight.

**Docs / Reports:**
- `.asc/audit-report.md` (already exists — 2026-04-10)
- `.asc/plan.md` (this file)
- `.asc/qg-report-v2.0.0.md` (new — Phase F1)
- `.asc/perf-report-v2.0.0.md` (new — Phase C3)
- `.asc/aso-audit-v2.0.0.md` (new — Phase D1)
- `.asc/review-templates.md` (new — Phase E3)

**Memory / profile:**
- `~/.claude/projects/-Users-ufuk/memory/project_tendril_bundle.md` (already exists — grandfather decision)
- `~/.agents/app-profiles/tendril.md` (populated with real data)
- `~/.agents/recovery/last-session.md` (updated each phase)

**Git:**
- Clean commit history with atomic commits per worker.
- Tag `v2.0.0`.

---

**End of plan.**
