# Tendril Habits — App Store Featuring Nomination Pitch

**Created:** 2026-04-11 (Phase B3 of v2.0.0 plan)
**Target:** App Store editorial team
**Submission command:**
```bash
asc nominations create \
  --app 6760949423 \
  --name "Tendril Habits v2.0.0 — Mindful Growth" \
  --type APP_UPDATE \
  --description "<pitch below>"
```
**Status:** DRAFT — submit after v2.0.0 is in review OR approved
**Reference:** `~/.agents/skills/generators/featuring-nomination/SKILL.md`

---

## Nomination Name
`Tendril Habits v2.0.0 — Mindful Growth`

## Type
`APP_UPDATE`

## Primary editorial angle

**Privacy-first wellness in a gamified market.** Tendril offers a zen garden metaphor that rewards mindful consistency — not pet care, not level grinding, not push-notification manipulation. In a category saturated with gamified habit trackers (Finch, Grit, Streaks with its paid wall), Tendril stands apart by combining:

1. **A living zen garden that visually reflects your consistency.** Every streak you keep waters the garden. Every missed day withers it. The garden transitions through Seedling → Sprouting → Growing → Flourishing → Radiant stages as your habits mature. No pet, no level, no extrinsic dopamine — just an emotional, beautiful artifact of your real-world progress.

2. **Complete privacy by design.** No account required. No analytics SDKs that track you across apps. No advertising. No server. Your habits live on your device and sync across your Apple devices via iCloud (end-to-end encrypted). TelemetryDeck is used for anonymous aggregate product analytics only — documented in the privacy policy + declared in the PrivacyInfo manifest.

3. **Apple Health auto-tracking without an account.** Link a habit to steps, water, exercise, or mindful minutes, and Tendril auto-completes it when you hit your goal. No manual logging, no data entry. This is a first-class feature that competitors either lock behind accounts or don't offer at all.

4. **Genuine iPad + Apple Watch experience.** v2.0.0 ships a proper NavigationSplitView layout for iPad regular size class (not a scaled-up iPhone UI), a Digital Crown-scrollable watch app with long-press undo, a 6-family widget (including Lock Screen accessory layouts and interactive complete-habit buttons on iOS 17+), and Dynamic Island Live Activities for time-bound habits.

## v2.0.0 highlights

v2.0.0 is the most ambitious Tendril update so far. Every improvement targets quality + depth, not breadth:

### What's new
- **In-App Review + TipKit feature discovery** — contextual prompts at moments of delight (all habits done, weekly review completed, 30-day streak) with 120-day throttle + version gating
- **Multi-type push notifications** — streak-at-risk reminders (time-sensitive), achievement unlock celebrations, lapsed-user re-engagement (day 2 / 7 / 14), weekly review ready notifications — all with granular per-category user controls
- **Interactive widgets** — complete habits directly from your Home Screen or Lock Screen without opening the app. systemSmall + Medium + Large + 3 Lock Screen accessory families
- **iPad NavigationSplitView** — sidebar + detail layout for iPad regular size class, with automatic fallback to TabView on iPhone
- **Digital Crown scrolling + long-press undo** on Apple Watch
- **Watch complication 6-entry timeline** — no more stale (0, 0) fallbacks
- **Garden ambient animation** — wind sway, parallax depth, occasional floating petals, flourishing-stage glow halo (all gated behind Reduce Motion)
- **Bloom celebration effect** — SwiftUI Canvas + TimelineView particle burst when you complete all habits for the day
- **Year-in-Review** — a 5-slide visual story available Dec 20 – Jan 5, shareable with friends
- **163 hardcoded font sizes** migrated to Dynamic Type + `@ScaledMetric` for accessibility
- **95+ icon buttons** get proper `.accessibilityLabel` or `.accessibilityHidden(true)` for VoiceOver
- **PaywallView + OnboardingView** no longer force dark mode — respect user system preference
- **HealthKitManager + NotificationManager + ThemeManager** promoted to class-level `@MainActor` (removed `@unchecked Sendable`)
- **Privacy manifest** now accurately declares TelemetryDeck anonymous analytics
- **Legal URLs** migrated from dead `tendril.app` domain to live GitHub Pages
- **Live Activity** `staleDate` set to end-of-day + `context.isStale` fallback UI
- **5 TipKit feature tips** — Streak Freeze, Weekly Review, Premium Themes, Garden Stage, HealthKit Auto-Track

### What's unchanged
- Private. Always was, always will be.
- No ads, no account, no cross-app tracking.
- Made by one developer working alone on the craft.

## Why this update deserves editorial consideration

1. **It's a genuine v2.0.0 — not a point release labeled "2.0" for marketing.** Every core system was touched: accessibility, retention, widgets, watch, privacy, iPad layout. The commit history shows 12+ atomic commits across 6 parallel tracks.

2. **Quality-first philosophy.** The audit + plan flow (included in `.asc/audit-report.md` + `.asc/plan.md`) documents a 6-track, 23-phase execution with verification gates between each. No shortcuts.

3. **Accessibility isn't an afterthought.** 163 hardcoded fonts removed. 95+ a11y labels added. Reduce Motion respected in every animation. Dynamic Type works to accessibility sizes.

4. **Swift 6 strict concurrency end-to-end.** `SWIFT_STRICT_CONCURRENCY: complete` throughout. No `@unchecked Sendable` except where explicitly justified (StoreKit 2 canonical pattern in SubscriptionManager).

5. **The developer story.** TheKnack is a one-person operation shipping privacy-first apps. Tendril is their flagship wellness product. Featuring this update signals App Store support for indie quality craft.

## Best feature for a hero card

**The zen garden.** It's unique in the category, visually striking, emotionally resonant, and genuinely differentiated. An editorial hero shot of the Flourishing garden stage + a headline like "Habits that bloom" would land.

## Screenshots to highlight

1. Hero — Today view with garden at Sprouting stage (from `.asc/plan.md §D6`)
2. Garden progression — split view showing Seedling → Radiant
3. Apple Health auto-tracking — steps / water / exercise auto-completing
4. iPad NavigationSplitView — shows the new tablet experience
5. Interactive widget + Live Activity — Lock Screen accessory + Dynamic Island
6. Watch app — Digital Crown scrolling + complication

## Submission timing

- **Submit the nomination AFTER v2.0.0 enters review** (or immediately after approval). Apple's editorial team prefers nominations tied to a known-good build.
- **Avoid Fridays + Apple holiday blackout weeks** (late December, WWDC week in June).
- **Pair with In-App Events** (see `.asc/in-app-events.md`) — a scheduled Spring Growth Challenge event + a nomination is a stronger editorial story than the nomination alone.

## Contact
**theknack2020@gmail.com** — TheKnack primary contact + developer of record.

---

**Next action:** When v2.0.0 submission is accepted (Phase F4), run the `asc nominations create` command above. Agent will auto-fire the nomination per CLAUDE.md "Featuring Nomination ZORUNLU" rule.
