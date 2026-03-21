# GSD State

**Active Milestone:** —
**Phase:** 6 milestones complete. Ready for App Store submission.
**Branch:** main
**Last Updated:** 2026-03-21

## Completed Milestones

### M001: MVP ✅
Habit CRUD, streaks, heatmap, widget, notifications, paywall, settings

### M002: Growth Features ✅
Zen garden, weekly review, 9 achievements, streak freeze, CloudKit sync

### M003: Localization ✅
5 languages (EN, JA, KO, DE, PT-BR), 80+ string keys

### M004: Launch Readiness ✅
4-screen onboarding, share streak card, haptic feedback system

### M005: App Store Readiness ✅
Privacy policy, App Store metadata in 5 languages

### M006: IAP Compliance & Submission Pipeline ✅
- Apple IAP compliance: trial disclosure, Terms of Use, cancellation info
- Paywall: dynamic CTA, trial pricing, annual pre-selected
- Free trials: 7-day annual, 3-day monthly
- Fastlane: build → TestFlight → metadata → submit
- ASC API integrated
- Demo data generator + screenshot automation

## Apple IAP Compliance Checklist ✅
- [x] Trial duration visible on pricing cards
- [x] Full subscription terms: price, period, auto-renewal
- [x] Cancellation instructions (Settings → Apple ID → Subscriptions)
- [x] Terms of Use accessible from paywall
- [x] Privacy Policy accessible from paywall
- [x] Restore Purchases button visible
- [x] Dynamic pricing from StoreKit (no hardcoded prices)
- [x] IDFA: false (no tracking)
- [x] IAPs submitted with binary (same build)

## Stats
- 34 Swift files
- 5 languages, 80+ localization keys
- 6 milestones, 10 commits on main
- Fastlane: 6 lanes ready

## Submission Steps
1. `cd /Users/ufuk/IOS/Tendril`
2. `bundle exec fastlane build` — archive IPA
3. `bundle exec fastlane testflight_upload` — upload to TestFlight
4. `bundle exec fastlane upload_metadata` — push metadata + screenshots
5. `bundle exec fastlane submit_review` — submit for review
   OR: `bundle exec fastlane release` — all in one

## Blockers
- (none)
