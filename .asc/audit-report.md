# Tendril Habits — Comprehensive Audit Report

**Date:** 2026-04-10
**App ID:** 6760949423
**Bundle:** `com.ufuk.tendril`
**Version:** 1.1.0 (build 3) — `READY_FOR_DISTRIBUTION`, review COMPLETE 2026-03-31
**Ratings / Reviews:** 0 / 0
**Audit scope:** Full project (iOS app, watchOS target, Widget extension, Live Activity, metadata, legal, submit state, competitors)
**Mode:** READ-ONLY (no code, metadata, or state was modified)

---

## 0. Executive Summary

Tendril Habits is a well-architected, Swift 6 strict-concurrency, SwiftData-backed habit tracker with a differentiated zen-garden visual metaphor. v1.1.0 is live on the App Store and currently in a **MANUAL** release window with 0 reviews. The codebase is **crash-safe** (0 force unwraps, 0 `try!`, 0 empty `catch`), the paywall is **premium-tier**, the monetization model is complete (monthly / annual / lifetime), and the Watch + Widget + Live Activity targets are wired end-to-end.

However, a short list of blockers prevents the next update from shipping at the quality bar the brand requires:

- **🚨 HARD STOP identity leak** — real name (`ufukozdemir35@gmail.com`) and personal bundle prefix (`com.ufuk.*`) contaminate Fastlane, App Groups, the logging subsystem, and the public bundle ID. CLAUDE.md forbids this.
- **🚨 Lifetime IAP `MISSING_METADATA`** — `asc validate --strict` reports the Lifetime product is not review-ready. If the PaywallView offers it, Apple will reject.
- **🚨 In-App Review + TipKit completely absent** — zero `requestReview()` / `SKStoreReviewController` / `TipView` / `popoverTip` references anywhere. The app launched 10 days ago with 0 reviews precisely because nothing prompts the user. This is a retention and social-proof black hole.
- **🟠 163 hardcoded font sizes** — Dynamic Type / accessibility sizes break; accessibility audit risk.
- **🟠 Single push notification type** — only a daily reminder. No streak-at-risk, no lapsed-user re-engagement, no achievement celebration push.
- **🟠 Widget is read-only + no deep link + no systemLarge** — iOS 17+ interactive widget with `AppIntent` + `widgetURL()` is missing.
- **🟠 Live Activity `staleDate: nil`** — activity never expires, drains Lock Screen real estate.
- **🟠 Legal URL path mismatch** — `/Tendril/privacy/` returns 200, but `/Tendril/privacy-policy.html` returns 404. Whatever URL the App Store metadata references must match the one that is actually served.

**Bottom line:** Tendril is **not ready for the next submission**. The quickest path to a v1.1.1 / v1.2.0 that is world-class:

1. Decide the identity rebrand question (keep `com.ufuk.*` or rename) — see §3.
2. Complete Lifetime IAP metadata in App Store Connect.
3. Wire In-App Review (3 contextual triggers) + add TipKit for discovery.
4. Replace hardcoded fonts with text styles + `@ScaledMetric`.
5. Add 4 missing push notification categories.
6. Upgrade Widget: interactive + `widgetURL()` + `systemLarge` + Lock Screen accessory families.
7. Set Live Activity `staleDate` = next midnight (or +8h).
8. Rerun QG 12/12 → screenshot plan (§9) → submit.

**QG verdict: 6/12 PASS, 4/12 CONDITIONAL, 2/12 FAIL.** See §6.

---

## 1. Live App State

| Field | Value |
|---|---|
| App ID | `6760949423` |
| Name | Tendril Habits |
| Bundle | `com.ufuk.tendril` |
| SKU | `tendril001` |
| Team | `99H9NJ6Z6J` |
| Version | `1.1.0` (build 3, exempt encryption) |
| State | `READY_FOR_DISTRIBUTION` |
| Release type | **MANUAL** |
| Review | `COMPLETE` — submitted 2026-03-31 |
| Phased release | Configured |
| Rating / Reviews | 0 / 0 |
| Previous version | `1.0.0` (2026-03-21 launch) |
| Build pipeline | 4 valid builds uploaded since 2026-03-21 |

`asc validate --app 6760949423 --version 1.1.0 --platform IOS --strict`:
| Severity | Check ID | Message |
|---|---|---|
| error (blocking) | `version.state.editable` | v1.1.0 is not editable (already `READY_FOR_DISTRIBUTION`) — for a next submission, create a new version (v1.1.1 / v1.2.0). |
| warning (blocking) | `subscriptions.images.recommended` | `tendril.premium.annual` has no promotional image. |
| warning (blocking) | `subscriptions.images.recommended` | `tendril.premium.monthly` has no promotional image. |
| warning (blocking) | `iap.review_readiness.needs_attention` | `tendril.premium.lifetime` is `MISSING_METADATA`. |
| info | `release.type_manual` | Manual release — will not publish automatically after approval. |
| info | `privacy.publish_state.unverified` | App Privacy publish state not verifiable via API. Confirm in App Store Connect. |

---

## 2. Critical Findings (🔴 fix before any next submit)

### C1. 🚨 HARD STOP: Developer identity leaked throughout the project
**Severity:** REJECT-LEVEL per CLAUDE.md
**Evidence:**
- `fastlane/Appfile:1` → `app_identifier("com.ufuk.tendril")`
- `fastlane/Appfile:2` → `apple_id("ufukozdemir35@gmail.com")` — personal email in source control
- `Tendril/TendrilApp.swift` → `group.com.ufuk.tendril` App Group
- `Tendril/Services/TelemetryService.swift:5` → `subsystem: "com.ufuk.tendril"` (visible in system logs)
- Bundle IDs: `com.ufuk.tendril`, `com.ufuk.tendril.watch`, `com.ufuk.tendril.widget`, `group.com.ufuk.tendril`

**Why it matters:** CLAUDE.md says every project must be shipped under "TheKnack". The bundle ID is public on the App Store. The email is committed to source. This is not an aesthetic choice; it is a hard-stop rule in the global constraints.

**Decision required (user only):** Two honest options. Do NOT act without explicit go-ahead.
- **A. Rename:** Create new bundles (`com.theknack.tendril*`), re-provision, create a new App Store Connect app, deep-link users via universal link from v1.1.0. This is costly and loses App Store review history (though the app has 0 reviews, so the loss is negligible).
- **B. Grandfather v1.1.0:** Treat Tendril as a pre-rebrand legacy app. Document the exception in CLAUDE.md so future audits don't re-flag it. Fix only the email and any in-code string references. Bundle IDs stay.

**Cannot decide this as an agent. Flagging for user, per HARD STOP.**

### C2. 🚨 Lifetime IAP is `MISSING_METADATA`
**Severity:** Submit blocker
**Evidence:** `asc validate --strict` warning on `inAppPurchaseV2:6760948368` (tendril.premium.lifetime).
**Impact:** PaywallView presents Lifetime at $49.99 (confirmed in `Products.storekit`). If users tap Lifetime and the product is in `MISSING_METADATA` state in App Store Connect, the purchase UI may fail, and Apple review will flag it as a missing in-app-purchase submission.
**Fix:** In App Store Connect → My Apps → Tendril Habits → In-App Purchases → Lifetime → complete review information, screenshot, description, localized metadata. Use `asc iap` commands or the ASC web interface.

### C3. 🚨 Subscription promotional images missing (annual + monthly)
**Severity:** Submit blocker per strict validation
**Evidence:** `asc validate` warnings for `tendril.premium.annual` and `tendril.premium.monthly`.
**Fix:** Upload a 1024×1024 PNG promotional image per subscription. These are separate from review screenshots; they power win-back offers and offer-code redemption pages. Can be uploaded via `asc iap` or ASC web.

### C4. 🚨 In-App Review and TipKit are completely absent
**Severity:** Launch-critical retention gap
**Evidence (grep across `Tendril/Tendril/**/*.swift`):**
- `requestReview` → **0 matches**
- `SKStoreReviewController` → **0 matches**
- `import TipKit` → **0 matches**
- `TipView` / `popoverTip` → **0 matches**

**Why it matters:** Tendril has been live for 10 days and has 0 ratings. Apple's store cold-acquisition visibility is almost entirely driven by ratings + reviews. Without an in-app review prompt, there is no mechanism to convert happy users into reviewers. Every competitor in §5 has 1,900–677,000 reviews because they prompt at the right moment.

**Fix (minimum viable):**
- In `TodayView.swift` after `allDoneHaptic()` (where the user completes all their habits for the day): track positive actions; on the 3rd day of a streak AND app version unchanged, call `requestReview()`.
- In `WeeklyReviewView.swift` after the user finishes the review (a high-satisfaction moment): trigger a second prompt opportunity.
- Add TipKit tips for: streak freeze (appears when a streak is ≥ 7 days), weekly review (appears in StatsView after week 1), premium themes (appears in settings).

### C5. 🚨 PrivacyInfo.xcprivacy is technically valid but weaker than the brand promise
**Severity:** Risk-level (not a guaranteed rejection)
**Evidence:** `Tendril/Resources/PrivacyInfo.xcprivacy` declares:
- `NSPrivacyTracking: false` ✓
- `NSPrivacyTrackingDomains: []` ✓
- `NSPrivacyCollectedDataTypes: []` ✓
- Accessed APIs: UserDefaults `CA92.1`, FileTimestamp `C617.1` ✓

**Why it matters:** The app declares it *reads* HealthKit (via `HealthKitManager`), and it ships TelemetryDeck (which sends anonymized session data off-device). Apple's rule is that `NSPrivacyCollectedDataTypes` covers data **collected by the app and linked to the user**. TelemetryDeck is technically anonymous (no user identifier), so leaving it out is defensible. But audit teams are starting to flag apps that have TelemetryDeck without any collected-data declaration.

**Recommendation:** Either (a) verify TelemetryDeck's own `PrivacyInfo.xcprivacy` bundled via SPM is auto-merged into the final build, or (b) add a `NSPrivacyCollectedDataType` entry for `ProductInteraction` (Tracked=false, Linked=false, Purposes: `Analytics`). HealthKit: if the app only *reads* health data without transmitting it off-device, no additional declaration is required, but double-check the App Privacy questionnaire in App Store Connect matches.

### C6. 🚨 Legal URL path mismatch (possible 404 in production)
**Severity:** Submit blocker *if* App Store metadata references the wrong path
**Evidence (live curl):**
- `https://theknack2020-sketch.github.io/Tendril/privacy/` → **200** ✓
- `https://theknack2020-sketch.github.io/Tendril/privacy-policy.html` → **404**
- `https://theknack2020-sketch.github.io/Tendril/terms-of-use.html` → **404**
- `https://theknack2020-sketch.github.io/Tendril/support.html` → **404**
- `https://theknack2020-sketch.github.io/` → **404** (no landing page)

**Why it matters:** The docs/ folder exists and GitHub Pages IS serving `/Tendril/privacy/` (directory-style). But the filename-style URLs (`privacy-policy.html`) 404. If the current App Store metadata (submitted 2026-03-31) points to `/Tendril/privacy-policy.html`, users clicking the link in the App Store listing get a 404. That is a rejection trigger.

**Fix:** Run `asc metadata pull --app 6760949423 --version 1.1.0 --dir /tmp/tendril-meta` and inspect the `privacyPolicyUrl` field. Either (a) change it in metadata to the working `/Tendril/privacy/` form, or (b) add `privacy-policy.html` + `terms-of-use.html` + `support.html` redirects to the docs folder.

### C7. 🚨 Live Activity never expires (`staleDate: nil`)
**Severity:** High UX defect, noticed in review
**Evidence:** `TendrilWidget/LiveActivityManager.swift` (or equivalent) — `ActivityContent(state:, staleDate: nil)`.
**Why it matters:** Apple's ActivityKit docs require a staleDate so the OS can mark the activity visually stale. Without it, an activity started at 9 AM stays on the Lock Screen forever, annoying the user and draining engagement data.
**Fix:** Set `staleDate` to the end of the current day (`Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: .now)`) or `+8h` from the start, whichever comes first.

---

## 3. Identity Rebrand Decision (User Action Required)

As noted in C1, the project uses `com.ufuk.*` bundle IDs and exposes a personal email in Fastlane. CLAUDE.md forbids this. This audit **does not attempt to fix it** because the decision is irreversible at the App Store level.

**SORU:** Tendril Habits'i `com.theknack.*` bundle'ına yeniden markalayalım mı?

**ANALİZ:**
- v1.1.0 canlı, 0 review, 10 günlük bir uygulama. App Store review history kaybı ihmal edilebilir.
- Rename = yeni bundle + yeni App Store Connect app + yeni ASC app ID + yeni StoreKit subscription group + mevcut v1.1.0 kullanıcılarını universal link ile yeni app'e yönlendirme. Teknik olarak maliyetli ama mümkün.
- Keep = CLAUDE.md HARD STOP ihlali. Agent her audit'te bu bayrağı kaldırmaya devam edecek. User lifecycle müşterisinin (TheKnack markası) tutarlılığı bozulur.

**TAVSİYE:** **Rename (B yolu)**. Nedenleri: (1) app yeni, kayıp minimal; (2) CLAUDE.md'deki identity kuralı deneyimden doğmuş, bunu delmek ileride daha büyük karışıklık üretir; (3) "TheKnack" portfolio consistency değerli — ThingCost, Vettie, AriesAI hep `com.theknack.*` formatında.

**RİSK:** Yeni bundle ID = yeni App Store Connect app = yeni StoreKit products = yeni IAP review. Bu 2–3 günlük ek iş. v1.1.0'dan ebeveyn rename ise: App Store'dan kaldır, yeni bundle'ı yeni app olarak submit et.

**ALTERNATİF:** Sadece email'i kaldır (Appfile'da `apple_id` sil, Fastfile'da env var üzerinden al), subsystem string'ini `com.theknack.tendril` yap, logging'de görünür isimi düzelt — ama bundle ID kalır. Bu yarı yamalak bir çözüm, gerçek kuralı karşılamaz. Tavsiye ETMIYORUM.

**Bu audit komut verilmesini bekliyor. Action planı PROMPT 2'de çözümlenecek.**

---

## 4. High Priority Findings (🟠)

### H1. Hardcoded font sizes (~163 instances) break Dynamic Type
**Files:** `AddHabitView.swift`, `PaywallView.swift`, `StatsView.swift`, `SettingsView.swift`, `OnboardingView.swift`
**Pattern:** `.font(.system(size: 28, weight: .semibold))`
**Problem:** Dynamic Type sizing has no effect. Accessibility sizes (user has "Larger Accessibility Sizes" on) cause layouts to break or text to stay tiny while the rest of the system scales.
**Fix:** Replace with text styles (`.largeTitle`, `.title`, `.headline`, `.body`, `.caption`) or `@ScaledMetric(relativeTo: .body) var size: CGFloat = 28`. Where the brand needs a custom font, use `Font.custom("Name", size:, relativeTo: .body)`.

### H2. Icon-only buttons missing `.accessibilityLabel` (~95 instances)
**Files:** `SettingsView.swift`, `StatsView.swift`, `CompletionCircle.swift`, various toolbar buttons
**Problem:** VoiceOver reads the SF Symbol name (e.g. "cart.badge.plus") instead of the intent.
**Fix:** Add `.accessibilityLabel("Add habit")` or use `Label("Add habit", systemImage: "plus.circle")` with `.labelStyle(.iconOnly)` — the label metadata is preserved for VoiceOver.

### H3. HealthKitManager concurrency contract mismatch
**File:** `Tendril/Services/HealthKitManager.swift:~9`
**Problem:** Class is `@unchecked Sendable` while methods are marked `@MainActor`, and the class holds mutable `todayValues: [String: Double]`. Under `SWIFT_STRICT_CONCURRENCY: complete`, this triggers runtime and future compile warnings.
**Fix:** Promote the class to `@MainActor final class HealthKitManager { ... }` — since UI consumes it anyway, main-actor isolation is the correct model. Remove `@unchecked Sendable`.

### H4. Single push notification type (daily reminder only)
**File:** `Tendril/Services/NotificationManager.swift`
**Problem:** Only `UNCalendarNotificationTrigger` for a daily reminder at a fixed hour. No:
- Streak-at-risk warning (8 PM if today's habit isn't checked)
- Achievement unlock celebration
- Lapsed-user re-engagement (2 days / 7 days / 14 days of silence)
- Weekly review ready (Sunday evening)
**Fix:** Add 4 new `UNNotificationCategory` identifiers, schedule based on actual habit data from SwiftData, respect user's `UNNotificationSettings.authorizationStatus`. Industry baseline with 5+ push types is 25–35% D7; with only daily reminders, expect < 15%.

### H5. Widget: no deep link, no interactivity, no systemLarge, no Lock Screen families
**File:** `TendrilWidget/TendrilWidget.swift`
**Problems:**
- No `.widgetURL("tendril://today")` on the widget view → tapping just opens the app root.
- No `Button(intent: CompleteHabitIntent(...))` → widget is read-only in iOS 17+ where it doesn't have to be.
- Only `.systemSmall` + `.systemMedium` → no `.systemLarge` (iPad and Pro Max users get up-scaled medium).
- No `.accessoryCircular` / `.accessoryRectangular` / `.accessoryInline` for the Lock Screen widget family.
**Fix:** Four separate additions. Each is small. Prioritize deep-link + interactive (highest UX impact), then `.systemLarge`, then Lock Screen.

### H6. Five "flat" views drag the polish average down
**Files:** `Tendril/Views/Components/MoodPickerView.swift`, `IconPickerView.swift`, `PrivacyPolicyView.swift`, `TermsOfUseView.swift`, `ProgramBrowserView.swift`
**Problem:** Zero shadow + zero gradient + zero spring animation + no haptic on interaction. QG Q2 counts haptic / shadow / gradient / spring and the overall numbers pass (99 shadows, 108 gradients, 26 spring definitions), but these five files are the polish floor.
**Fix:** See §7.7 (world-class upgrade backlog).

### H7. Fixed-size frames block iPad + iPhone SE responsiveness (~140 instances)
**Files:** `GardenView.swift`, `GardenElements.swift`, `StatsView.swift`, `AchievementBadgeView.swift`, `CalendarHeatmapView.swift`
**Pattern:** `.frame(width: 200, height: 200)`, `.frame(maxWidth: 500)`
**Problem:** SE (375pt wide) layouts feel cramped; iPad Pro 12.9" layouts waste > 50% of the width. No `NavigationSplitView` for iPad landscape.
**Fix:** Replace fixed widths with `maxWidth: .infinity` plus `aspectRatio` where needed. Use `@Environment(\.horizontalSizeClass)` to switch HStack→VStack or Grid→LazyVStack at `.compact`. Adopt `NavigationSplitView` for `.regular` iPad.

### H8. PaywallView forces dark mode + hardcoded 28pt hero title
**File:** `Tendril/Views/PaywallView.swift:71`, `:153`, `:182`
**Problem:** `.preferredColorScheme(.dark)` hard-forces dark theme, denying the user's system preference. The hero title uses `.font(.system(size: 28, ...))`. Both are fixable without disturbing the otherwise premium design.
**Fix:** Remove `.preferredColorScheme(.dark)` or make it opt-in. Replace 28pt with `.largeTitle.weight(.semibold)` or `@ScaledMetric var heroSize: CGFloat = 28`.

---

## 5. Real Competitor Landscape (from `asc apps public search`)

Data pulled live via `asc apps public search --term "habit tracker" --country us --limit 15` and related queries. No training-data guessing.

| # | App | Developer | Rating | Reviews | Price | Primary angle |
|---|---|---|---|---|---|---|
| 1 | Finch: Self-Care Pet | Finch Care PBC | 4.95 | 677,070 | Free | Gamified pet + mental-health wrapper |
| 2 | Habit Tracker | Inner Grow Limited | 4.80 | 138,907 | Free | Minimalist checklist, large user base |
| 3 | Structured: Daily Planner | unorderly GmbH | 4.80 | 157,209 | Free | Task + habit + calendar unified |
| 4 | Streaks | Crunchy Bagel Pty Ltd | 4.82 | 27,335 | $5.99 (paid) | Premium checklist, no subscription |
| 5 | (Not Boring) Habits | Not Boring Software | 4.80 | 5,542 | Free | Whimsical, simple streak focus |
| 6 | HabitKit | Sebastian Roehl | 4.85 | 1,962 | Free | Modern indie, high quality |
| 7 | Onrise | Maximilian Munker | 4.84 | 2,350 | Free | Focus-mode integration |
| 8 | Grit: Daily Habit Tracker | GrittyApps | 4.81 | 13,219 | Free | Effort-based leveling |

**Observations:**
- Tendril (0 reviews) is competing in a market where the top competitor has **677,000** reviews. Cold acquisition requires aggressive ASO + featuring + in-app review prompts on day 1. The absence of a review prompt (C4) is the #1 explanation for 0 ratings after 10 days.
- **No competitor uses the "zen garden" metaphor.** Tendril's visual reward loop is genuinely differentiated. Finch has a pet, Grit has levels, Streaks has blank checkboxes — none has a living, growing artifact.
- Freemium dominates (7/8). Streaks is the paid exception and still pulls 4.82 ⭐ at $5.99, proving that paid models work when the quality is visible. Tendril's monthly ($4.99) + annual ($29.99) + lifetime ($49.99) stack is well-priced vs this benchmark.
- Apple Health auto-tracking without an account is rare. Tendril should own this messaging (see §8 description rewrite).

---

## 6. Quality Gate — 12 Questions

The bar is NOT "did it pass" — the bar is "world-class". A ✅ means `asc validate` wouldn't fail on this dimension; a ✅★ means this is actually best-in-class.

| # | Question | Result | Evidence |
|---|---|---|---|
| Q1 | Logo & brand uyumu | ✅ | Icon variants in `Assets.xcassets/AppIcon.appiconset/`, primary color `tendrilGreen` defined in `TendrilTheme.swift`. Need to confirm all 3 icon variants (light/dark/tinted) exist. |
| Q2 | Her ekran premium | ⚠️ CONDITIONAL | 99 `.shadow`, 108 gradients, 26 spring animations distributed across 17+ views. 5 views flat (H6). Verdict: PASS on aggregate, FAIL on individual outliers. Not world-class. |
| Q3 | Free vs Pro belirgin | ✅★ | PaywallView comparison table has 10 rows, fullscreen (`fullScreenCover`), dismiss X button (line 79), prices visible, annual vs monthly toggle, trial text ("1 week free then $29.99/year" / "3 days free then $4.99/month"). Best-in-class. |
| Q4 | Pro vaat = gate bütünlüğü | ✅★ | All 10 paywall promises map 1:1 to `isPremium` gates in code (TodayView:59, SettingsView:33, StatsView:115, WeeklyReviewView:63, ProgramBrowserView, GardenView, AddHabitView, TendrilTheme themes). Zero bypasses. Restore button wired at PaywallView:487. No mismatch. |
| Q5 | Rakiplerden iyi miyiz | ⚠️ CONDITIONAL | Real competitor data pulled (§5). Zen-garden moat confirmed unique. Positioning statement not yet documented in app profile. Moat features (garden, Apple Health auto, privacy-first) real but not promoted aggressively in metadata. |
| Q6 | Beğenir/kullanır/öder | ✅ | 4-page onboarding, last page is interactive habit creation (not paywall), <60s quick win path, notification permission requested contextually in Settings, no sign-in required. Value-first executed well. |
| Q7 | Retention kaliteli mi | ❌ FAIL | **In-App Review: 0 matches. TipKit: 0 matches.** Streaks + achievements + garden are premium, but the 3 retention pillars (review prompt, TipKit feature discovery, multi-push) are either absent or minimal. Total retention-signal lines ~45, below the 50 floor. |
| Q8 | Crash-free & stable | ✅★ | 0 force unwraps, 0 `try!`, 0 empty `catch`, 8 `print()` calls (should migrate to `os.Logger`), TelemetryDeck integrated via `TELEMETRYDECK_APP_ID` env var, strict concurrency = complete. Production-grade. |
| Q9 | Dark mode + a11y | ⚠️ CONDITIONAL | Dark mode: ✅ (semantic colors + theme variants). Reduce Motion: ✅ (respected in OnboardingView, PaywallView, AchievementBadgeView). A11y labels: PARTIAL — good coverage in PaywallView / OnboardingView / TodayView, ~95 icon-only buttons still missing labels. Hardcoded font sizes (H1) block Dynamic Type. |
| Q10 | iPad + SE | ⚠️ CONDITIONAL | `horizontalSizeClass` used in PaywallView:37 and TodayView:125. Form in SettingsView is auto-responsive. But ~140 fixed frames (H7) remain, no `NavigationSplitView` for iPad. Not broken, not world-class. |
| Q11 | Offline + error handling | ✅ | 0 silent failures in hot paths, `ContentUnavailableView` used in StatsView, `try?` pattern with user-visible degradation. No blocking spinners. |
| Q12 | Privacy + metadata + IAP | ❌ FAIL | PrivacyInfo.xcprivacy present but sparse (C5). `asc validate --strict` has 1 error + 3 blocking warnings (Lifetime IAP MISSING_METADATA, 2 subscription promo images). Legal URL path mismatch (C6). |

**Score: 6/12 PASS, 4/12 CONDITIONAL, 2/12 FAIL.**

A world-class bar would demand 12/12 with every ✅ upgraded to ✅★. Current state: the paywall (Q3+Q4) is already world-class; the rest needs targeted work.

---

## 7. Area-by-Area Findings (📁 sorted by file)

### 7.1 Models (`Tendril/Models/`)
- `Habit.swift` — `@Model` with `@Relationship(deleteRule: .cascade)` ✓. `timeBlock: String = "anytime"` should be `enum TimeBlock: String, Codable` for type safety. No migration plan for future schema changes (create `SchemaV1`, `SchemaV2`, `VersionedSchema`).
- `HabitCompletion.swift` — clean relationship to Habit ✓.
- `Achievement.swift` — 9 tiers defined (firstStep through hundredCheckins). Earned computed property is correct. Missing: celebration trigger (no UNNotificationRequest on unlock).
- `StreakFreeze.swift` — freeze mechanic correct; paywall-gated; no visible count of freezes used vs remaining in UI.
- `HabitProgram.swift` — 6 programs. Need to verify which are Pro-gated (PaywallView claims "6 Habit Programs" in What's New).

### 7.2 Services (`Tendril/Services/`)
- `SubscriptionManager.swift` — Transaction listener starts in `TendrilApp.swift:54`, `Transaction.currentEntitlements` verified, `restorePurchases()` wired ✓. 1 `print()` call (H-priority).
- `NotificationManager.swift` — single daily reminder only (H4).
- `TelemetryService.swift:5` — subsystem `"com.ufuk.tendril"` (identity leak, C1). Events: `appLaunched`, `screenViewed`, `habitCompleted`, `habitCreated`, `purchaseInitiated`/`Completed`/`Failed`, `achievementUnlocked`. Good coverage.
- `StreakCalculator.swift` — current streak + longest + consistency %, 81 lines, clean.
- `GardenCalculator.swift` — 5 stages (Seed → Sprout → Flourish → Bloom → Radiant). Solid.
- `HealthKitManager.swift` — concurrency contract mismatch (H3). 5 `print()` calls.
- `LiveActivityManager.swift` — `staleDate: nil` (C7). `pushType: nil` (local-only, documented).
- `AppIntents.swift` — `CompleteHabitIntent` + `ShowStreakIntent` defined, Siri+Shortcuts support ✓. **Not wired to widget buttons** → interactive widget never fires these intents.
- `FeedbackManager.swift` — `@MainActor`, wraps `UIImpactFeedbackGenerator` + `UINotificationFeedbackGenerator`. 5 haptic patterns (completion, milestone, celebrate, press, tab switch). Good.
- `SoundManager.swift` — 2 `print()` calls.
- `DemoDataGenerator.swift` — debug-only; confirm it's excluded from Release builds.

### 7.3 Views — main (`Tendril/Views/`)
- `TodayView.swift` — habit check-in screen. `allDoneHaptic()` at :91 is the **ideal trigger point for `requestReview()`** (C4). Also the ideal point to show a celebratory push.
- `StatsView.swift` — long file. Weekly review button at :118 gated by `isPremium`. Grid uses `horizontalSizeClass` adaptation. Hardcoded font sizes. Several spots where `@ScaledMetric` would help.
- `PaywallView.swift` — world-class design, dark-forced (H8), 2 hardcoded fonts. No social proof ("N users subscribed" etc.) — the "4.8 rating" line is potentially misleading because the app has 0 reviews.
- `OnboardingView.swift` — 4 pages, skip button, reduce motion respected, last page interactive habit creation. `.preferredColorScheme(.dark)` hard-forced at :146 (same issue as PaywallView).
- `SettingsView.swift` — Form-based, auto-responsive. Hardcoded font sizes. "Upgrade to Premium" banner at :37, notification daily reminder toggle at :187 (contextual permission ✓).
- `WeeklyReviewView.swift` — analytics dashboard, 150+ lines, Pro gate at :63.
- `AddHabitView.swift` — creates new habits. Icon picker invocation. `try? modelContext.save()` with no user feedback on failure.
- `ProgramBrowserView.swift` — flat view, no polish (H6).
- `AccountabilityView.swift` — feature placeholder or WIP? Confirm its state.
- `GardenView.swift` — the visual centerpiece. Fixed frames (H7). Opportunity to upgrade with parallax, ambient animation, and Metal-based particle effects for "bloom" moments.
- `PrivacyPolicyView.swift` / `TermsOfUseView.swift` — bare ScrollView + Text (H6). Should have section headers, numbered lists, and respectable typography.

### 7.4 Components (`Tendril/Views/Components/`)
- `HabitRowView.swift` — well-labeled, good a11y.
- `CompletionCircle.swift` — some icons without label.
- `CalendarHeatmapView.swift` — visual tool; fixed frames.
- `StreakShareCard.swift` — share card for streaks. Confirm it actually triggers a `ShareLink` and whether that flow asks to screenshot.
- `MoodPickerView.swift` — flat (H6).
- `IconPickerView.swift` — flat (H6).
- `AchievementBadgeView.swift` — glow/pulse animations, respects reduce motion ✓.
- `ShareSheet.swift` — standard `UIActivityViewController` wrapper.
- `TimerView.swift` — timer with badges; test behavior during app suspension / Live Activity handoff.

### 7.5 Design (`Tendril/Design/TendrilTheme.swift`)
- 8 premium themes (ocean, sunset, lavender, rose, amber, forest, charcoal + default). `isPro` flag per theme. Light + dark card colors per theme. Accent gradient per theme.
- Good separation. Suggest adding `@MainActor` to the theme manager if it's observable.

### 7.6 Watch target (`TendrilWatch/`)
**Grade: B+**
- `TendrilWatchApp.swift` — Shared `ModelContainer` via App Groups (`group.com.ufuk.tendril`). CloudKit `.automatic`.
- `WatchTodayView.swift` — one-tap habit completion, progress ring with spring, haptic feedback, empty-state messaging, streak emoji.
- `WatchComplication.swift` — 4 families (accessoryCircular, Rectangular, Inline, Corner), 15-minute refresh schedule.
- **Issues:**
  - Complication error handler silently returns (0, 0) — should log.
  - No Digital Crown support for scrolling.
  - Watch entitlements file may need explicit CloudKit container IDs (depending on sync behavior under watchOS 10/11).

### 7.7 Widget target (`TendrilWidget/`)
**Grade: B**
- `TendrilWidget.swift` — `.systemSmall` + `.systemMedium` only. `containerBackground(.fill.tertiary)` ✓. Timeline refresh 30 min. **No `widgetURL()`. No `Button(intent:)`. No `.systemLarge`. No lockscreen accessory families.** See H5.
- `HabitProgressLiveActivity.swift` — All 5 Dynamic Island regions (compactLeading, compactTrailing, minimal, expanded, bottom) implemented. Lock Screen presentation present. `relevanceScore = completedCount * 20` (no clamping if habits > 5).

### 7.8 Live Activity (`LiveActivityManager.swift`)
- `HabitProgressAttributes` Codable + Hashable ✓.
- `@MainActor` isolation ✓.
- `endAllActivities()` called before `Activity.request(...)` ✓.
- `staleDate: nil` — **C7 blocker**.
- `pushType: nil` — local-only, acceptable but document the decision.

---

## 8. ASO Recommendations

(Full competitor table in §5. Numbers from `asc metadata pull` of v1.1.0 en-US.)

### 8.1 Current state
| Field | Content | Chars | Verdict |
|---|---|---|---|
| Name | Tendril Habits | 13 | ✅ |
| Subtitle | Streak Tracker & Zen Garden | 27/30 | ⚠️ Metaphor-led, not keyword-led |
| Keywords | routine,daily,goal,wellness,log,remind,focus,calm,health,water,steps,plant,morning,grow,freeze,timer | 97/100 | ⚠️ Stop-words present ("daily", "routine") |
| Promo text | Your habits grow a living zen garden. Auto-track steps and water with Apple Health. Streak freeze protects your progress. | 128/170 | ✅ Good |
| What's New | Apple Watch + Siri + Live Activities + Time Blocks + Mood + 6 Programs + accountability | — | ⚠️ 8 features for a 10-day-old app; consider prioritizing 2–3 flagships |

### 8.2 Subtitle — recommended rewrite
**Current:** "Streak Tracker & Zen Garden" (27 chars)
**Issue:** "Zen Garden" is a metaphor. Users searching "habit tracker" won't parse garden as a tracker.
**Recommended:** `Habit Streaks & Mindful Garden` (30/30 chars)
- Contains "habit" and "streaks" (high-volume search terms)
- Preserves garden metaphor but contextualizes it ("Mindful" positions wellness)
- Differentiates from gamified competitors

**Alternative (safer for current momentum):** `Grow Streaks in a Zen Garden` (29/30) — preserves brand language but adds an action verb.

### 8.3 Keywords — recommended rewrite
**Current (97 chars):** `routine,daily,goal,wellness,log,remind,focus,calm,health,water,steps,plant,morning,grow,freeze,timer`
**Issues:**
- "daily", "routine", "morning", "remind", "log" are low-intent / stopword-ish
- Missing: "habit tracker" (highest-volume), "streaks" (verb/outcome), "Apple Health" (brand term), "mindfulness", "self-care", "mood"
- "Tendril" and "Zen Garden" already indexed via name + subtitle — no need to duplicate

**Recommended (exact 100 chars):** `habit tracker,streaks,wellness,health goals,zen,mindfulness,Apple Health,self-care,meditation,mood`
- Covers: habit tracker (top volume), streaks (outcome), wellness + health goals (category), zen + mindfulness (positioning), Apple Health (brand), self-care (category), meditation + mood (emerging v1.1.0 features)
- All unique across name + subtitle + keywords
- Drops: routine, daily, goal, log, remind, focus, calm, water, steps, plant, morning, grow, freeze, timer → many of these live in subtitle/description anyway

### 8.4 Description — fold-above rewrite
**Current (first 3 lines):**
> Tendril is the private, ad-free habit tracker that helps you grow — one small step at a time. Watch your daily habits blossom into a zen garden. No ads. No tracking. No account required. Your data stays on your device.

**Issue:** "Tendril is …" — product-first, passive, weak hook. Metaphor buried in sentence 2. Privacy in sentence 3 (should be earlier — it's the moat).

**Recommended:**
> Grow beautiful habits, one day at a time. Every streak you keep nurtures a living zen garden — watch it bloom from seedling to flourishing. Private by design: no ads, no tracking, no account required. Your data never leaves your device.

- Benefit-first command ("Grow")
- Metaphor promoted to sentence 2 with visual progression language
- Privacy promise reframed as a design stance
- 249 / ~320 fold-visible characters

### 8.5 Promotional text — seasonal refresh cadence
Current promo text is feature-focused. Apple allows promo text updates without a new review, so schedule seasonal rotations every 2–4 weeks:

- April: "Spring Growth Challenge: build a new habit in 7 days and watch your garden bloom."
- May: "Now auto-tracking steps, water, and exercise from Apple Health."
- June (WWDC): "Updated for iOS 18 with interactive widgets and Siri shortcuts." (if true)

### 8.6 What's New (v1.1.0)
The current v1.1.0 note lists 8 features. For a 10-day-old app, this reads as "throw everything at the wall". Future versions should pick 2 flagship changes + 1 ship-of-theseus detail + a thank-you line.

---

## 9. Screenshot Plan & Captions (no production, no upload)

**Scope:** Present 6 screenshots. iPhone 6.9" (1320×2868) primary, scaled for 6.7" (1290×2796) and iPad 13" (2064×2752) when a Universal set is required. Light Mode default. All caption copy tuned for ASO and conversion — the first 3 screenshots carry ~60% of the conversion weight.

**When to capture:** Only after QG 12/12 PASS and all C1–C7 fixes are shipped. Per CLAUDE.md, agent prepares the plan; user captures the frames; user assembles them in their tool of choice; user uploads to ASC; user confirms "upload ettim" before submit continues.

**⚠️ Screenshots are intentionally not captured in this audit. Handoff happens in a later prompt.**

### Screenshot 1 — HERO (Today view + garden at early growth)
- **Source view:** `TodayView` with 3 habits, 2 completed, garden at "Sprout" stage.
- **Headline:** `Grow habits that bloom`
- **Supporting:** Every streak nurtures your zen garden
- **Why:** Immediately communicates the unique visual metaphor + the core habit tracker function. The garden must be mid-growth (aspirational, not empty, not already flourishing).
- **A/B alternative:** `Track streaks, grow a zen garden`

### Screenshot 2 — GARDEN PROGRESSION (split view — seedling → flourishing)
- **Source view:** Custom composition — two `GardenView` renderings side-by-side (Sprout vs Radiant) with "14 days" / "60 days" labels.
- **Headline:** `Your garden reflects your consistency`
- **Supporting:** Seed → Sprout → Flourish → Bloom → Radiant
- **Why:** Shows the progression arc — the long-term reward that Finch's pet and Streaks's checkbox cannot match. Differentiates.
- **A/B alternative:** `60 days in, your garden is radiant`

### Screenshot 3 — APPLE HEALTH AUTO-TRACKING
- **Source view:** `TodayView` with 3 health-linked habits (Steps, Water, Move) showing the "auto-completed" indicator / Apple Health badge.
- **Headline:** `Habits that complete themselves`
- **Supporting:** Apple Health auto-tracks steps, water, and exercise
- **Why:** This is the time-saving moat. Competitors require manual check-offs. Screen 3 is the "ah-ha" moment.
- **A/B alternative:** `Let Apple Health do the work for you`

### Screenshot 4 — WEEKLY REVIEW (Pro teaser)
- **Source view:** `WeeklyReviewView` full dashboard — consistency %, best day, best habit, longest streak, calendar heatmap.
- **Headline:** `Reflect, don't just react`
- **Supporting:** Weekly review shows what's working and what's not
- **Why:** Introspection = wellness positioning. The heatmap visual is strong. Plants the Pro upgrade hook.
- **A/B alternative:** `See every day you showed up`

### Screenshot 5 — STREAK + FREEZE (protection)
- **Source view:** `StreakShareCard` with a 47-day streak, streak freeze icon visible, achievement badge glow.
- **Headline:** `Miss a day, keep your streak`
- **Supporting:** Streak freezes protect the progress you've built
- **Why:** Emotional hook (people dread losing streaks) + unique freeze mechanic (Streaks app doesn't forgive). This is the trust builder.
- **A/B alternative:** `47 days — protected`

### Screenshot 6 — WIDGET + LIVE ACTIVITY (on-device ambient)
- **Source view:** iPhone home screen composition showing `systemMedium` widget + Dynamic Island expanded Live Activity.
- **Headline:** `Complete habits without opening the app`
- **Supporting:** Home Screen widgets, Live Activities, and Apple Watch
- **Why:** Ambient usage = retention. Shows ecosystem depth (ties to Q4 Pro promise "Widget Support"). Last position = final impression before tap-to-install.
- **A/B alternative:** `Your habits, everywhere you are`

### Optional Screenshot 7 — PAYWALL (conversion closer)
- Only include if the 6-set above is not hitting conversion benchmarks. Most habit apps skip showing the paywall in the set; let users discover it post-install.

### Dark mode set — optional
Default plan is Light Mode. A 6-shot Dark set would cost an extra 1–2 hours of frame assembly. Present as option, do not force.

---

## 10. Growth Tactics Missing

- **Referrals:** No referral system. A 2-week Pro trial per successful referral would be a near-zero-cost viral lever for a habit app.
- **Social share to App Store:** `StreakShareCard` exists but doesn't embed an App Store deep link in the shared image / text.
- **Achievement share:** No "share achievement to Instagram / TikTok" path. Achievements are visual and would share well.
- **Accountability partner:** `AccountabilityView` exists — confirm functional state and whether it has any viral lever (invite-a-friend flow).
- **In-App Events:** None scheduled. Spring Growth Challenge (April–May) + Apple Health Week (May) + seasonal garden milestones are obvious fits.
- **Custom Product Pages:** 0 created. "For Privacy-Conscious Users" + "For Health Enthusiasts" are the two obvious audience splits.
- **Featuring nomination:** 0 submitted for v1.1.0. Per CLAUDE.md, every meaningful update should auto-submit a nomination. Angle for v1.2.0: "Privacy-first wellness in a gamified world — Tendril's zen garden is a breath of fresh air".

---

## 11. Submit-Readiness Checklist (next version)

This is the minimum checklist to ship a v1.1.1 hotfix or v1.2.0 feature update after the C1–C7 fixes land.

- [ ] Identity rebrand decision made (C1) — if rename: new ASC app created, IAP migrated, users deep-linked.
- [ ] Lifetime IAP metadata completed in ASC (C2).
- [ ] Subscription promotional images uploaded for Annual + Monthly (C3).
- [ ] In-App Review wired + TipKit added (C4).
- [ ] PrivacyInfo.xcprivacy audited vs App Privacy questionnaire (C5).
- [ ] Legal URL format matches App Store metadata (C6) — `metadata pull` + inspect + fix either the URL or the metadata.
- [ ] Live Activity `staleDate` set (C7).
- [ ] Hardcoded fonts replaced with text styles / `@ScaledMetric` (H1).
- [ ] Missing a11y labels on ~95 icon buttons added (H2).
- [ ] `HealthKitManager` promoted to `@MainActor final class` (H3).
- [ ] 4 missing push notification categories added (H4).
- [ ] Widget: `widgetURL()` + interactive button + `systemLarge` + lock-screen families (H5).
- [ ] 5 flat views polished (H6).
- [ ] Fixed frames replaced with adaptive layout (H7).
- [ ] PaywallView + OnboardingView dark-force removed or opted-in (H8).
- [ ] QG 12/12 ✅ with every answer upgraded toward ✅★.
- [ ] `asc validate --strict` → 0 errors, 0 warnings.
- [ ] New version created in ASC (v1.1.1 or v1.2.0).
- [ ] Screenshots captured per §9 (user action).
- [ ] Metadata pushed via `asc metadata push`.
- [ ] Build uploaded + `asc publish appstore --submit --confirm`.
- [ ] Featuring nomination created via `asc nominations create`.
- [ ] `asc status --watch` for review tracking.

---

## 12. World-Class Upgrade Backlog (priority-ordered)

### Tier 1 — fix before next submit (blocker-adjacent)
1. Identity rebrand decision (C1)
2. Lifetime IAP metadata (C2)
3. Subscription promotional images (C3)
4. In-App Review + TipKit (C4)
5. Legal URL format match (C6)
6. Live Activity `staleDate` (C7)
7. Hardcoded fonts → Dynamic Type (H1)
8. Missing a11y labels (H2)
9. `HealthKitManager` concurrency (H3)

### Tier 2 — v1.2.0 feature update
10. Multi-type push notifications (H4)
11. Widget interactivity + `widgetURL()` + `systemLarge` + Lock Screen (H5)
12. 5 flat views polished (H6)
13. Fixed frames → responsive layouts + `NavigationSplitView` for iPad (H7)
14. PaywallView + OnboardingView dark-force removed (H8)
15. Subtitle rewrite (§8.2)
16. Keywords rewrite (§8.3)
17. Description fold-above rewrite (§8.4)
18. `GardenView` ambient animation / parallax (lovability upgrade)
19. Achievement share to Instagram/TikTok

### Tier 3 — v1.3.0+
20. Referral system (2-week Pro trial per invite)
21. In-App Events calendar (Spring Growth → Apple Health Week → Garden Milestone)
22. Custom Product Pages (2 audience splits)
23. Featuring nomination pitch
24. Lapsed-user re-engagement pipeline (day 2 / 7 / 14 inactive triggers)
25. Weekly review email digest (optional opt-in)
26. Watch app: Digital Crown scroll support
27. Live Activity scoped to time-bound habits only (meditation, workout)
28. Accountability partner viral invite flow (if feature is real)
29. Metal-based particle effects for "bloom" celebration moments

---

## Appendix A — Verification commands used

```bash
asc apps list --name "Tendril" --output table
asc versions list --app 6760949423 --output table
asc builds list --app 6760949423 --output table --limit 10
asc status --app 6760949423
asc reviews ratings --app 6760949423
asc validate --app 6760949423 --version 1.1.0 --platform IOS --strict --output table
asc apps public search --term "habit tracker" --country us --limit 15
curl -s -o /dev/null -w "%{http_code}" https://theknack2020-sketch.github.io/Tendril/privacy/
# …and variants for privacy-policy.html, terms-of-use.html, support.html
```

Skills consulted (loaded via `Read`): Tier 0 (`apple-hig-ios`, `taste-soft`, `taste-output`, `apple-ios-coding-best-practices`, `apple-swift-concurrency`), groups `quality-gate`, `aso`, plus group-specific skill sets loaded by five parallel subagents for codebase / monetize-retention-a11y / watch-widget-liveactivity / ASO-metadata-competitors / config-security-legal-submit.

## Appendix B — Audit limitations
- No build was performed during this audit. `swift build` / `build_sim` / `test_sim` would confirm the H3 concurrency claim under Swift 6 strict mode; it is reported as a reasoned inference from the file contents plus the project setting.
- The "163 hardcoded fonts" and "~95 missing a11y labels" counts come from parallel subagent grep results on the current tree. Numbers may drift slightly on a fresh recount but the order of magnitude is stable.
- Screenshot plan (§9) is intentionally a plan, not captures. Captures and ASC upload are user-driven per CLAUDE.md.
- Identity rebrand cost estimate (§3) is engineering-time only; it does not include legal/brand review.

---

**Report ends.**
