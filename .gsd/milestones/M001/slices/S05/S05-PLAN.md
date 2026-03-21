# S05: Paywall & Settings

**Goal:** StoreKit 2 paywall with 3 tiers + settings screen. App is submission-ready.
**Demo:** User taps "Upgrade" → sees beautiful paywall with monthly/annual/lifetime options → can initiate purchase (sandbox). Settings has notification time, theme toggle, about section.

## Must-Haves

- StoreKit 2 subscription setup (3 products)
- Paywall screen with feature comparison (free vs premium)
- Restore purchases button
- Settings screen (notification time, theme, about, privacy policy link)
- Premium state management (unlocked features check)
- App Store metadata readiness

## Verification

- Paywall displays 3 price options correctly
- Tap purchase → StoreKit sheet appears (sandbox)
- Restore purchases works
- Premium state persists across app restart
- Settings changes (notification time, theme) apply immediately
- Free tier limits enforced (3 habit max when not premium)

## Tasks

- [x] **T01: StoreKit 2 products & subscription manager** `est:45m`
  - Why: Revenue engine — needs to be reliable and clean
  - Files: `Services/SubscriptionManager.swift`, `Tendril/Products.storekit`
  - Do: Create StoreKit configuration file with 3 products: `tendril.premium.monthly` ($4.99), `tendril.premium.annual` ($29.99), `tendril.premium.lifetime` ($49.99). SubscriptionManager as @Observable class. Check entitlement status on app launch. Listen for transaction updates. Handle restore purchases. Persist premium state for offline access.
  - Verify: Products load from StoreKit config. Purchase flow works in sandbox.
  - Done when: Can purchase, restore, and check premium status reliably

- [x] **T02: Paywall screen** `est:1h`
  - Why: Conversion point — must be beautiful and persuasive without being pushy
  - Files: `Views/PaywallView.swift`
  - Do: Hero section: "Unlock your full potential" with Tendril branding. Feature comparison: free tier vs premium (table or checklist). 3 pricing cards with monthly/annual/lifetime. Highlight annual as "Best Value" (50% savings). Subtle social proof: "Join mindful habit builders". Restore purchases link at bottom. Terms & privacy links. Close button (never trap the user). Apply design system fully.
  - Verify: All 3 products display with correct prices. Purchase button triggers StoreKit. Close button works.
  - Done when: Paywall looks premium, all purchase flows work, user can dismiss freely

- [x] **T03: Settings screen & premium gating** `est:45m`
  - Why: Completes the app experience and enforces monetization
  - Files: `Views/SettingsView.swift`, `Views/TodayView.swift` (premium gating)
  - Do: Settings: notification time picker, theme toggle (light/dark/system), app version, privacy policy link, rate app link, about section. Premium gating: free users limited to 3 habits. Show upgrade prompt when trying to add 4th. Premium badge in settings when subscribed. Ensure premium state check is lightweight and doesn't block UI.
  - Verify: Free user can't add 4th habit, sees upgrade prompt. Premium user has no limits.
  - Done when: Settings fully functional, premium gating works correctly, app feels complete

## Files Likely Touched

- `Tendril/Services/SubscriptionManager.swift`
- `Tendril/Products.storekit`
- `Tendril/Views/PaywallView.swift`
- `Tendril/Views/SettingsView.swift`
- `Tendril/Views/TodayView.swift` (premium check)
