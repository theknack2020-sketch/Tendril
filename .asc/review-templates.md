# Tendril Habits — App Store Review Response Templates

**Created:** 2026-04-12 (Phase E3 of v2.0.0 plan)
**Framework:** A.C.T. (Acknowledge → Connect → Take action)
**Reference:** `~/.agents/skills/appstore-review-response-writer/SKILL.md`
**Usage:** When reviews arrive, customize these templates per review. Do NOT copy-paste verbatim — personalize the "Connect" section.

---

## Template 1 — "App crashes"

**Trigger:** 1-2 star review mentioning crash, freeze, or "doesn't work"

> Thank you for taking the time to share your experience. We're sorry Tendril isn't working as expected on your device — stability is our top priority.
>
> Could you let us know which iPhone/iPad model and iOS version you're using? This helps us reproduce and fix the issue quickly. If possible, please email us at theknack2020@gmail.com with a brief description of when the crash happens (e.g., on launch, when completing a habit, when opening the garden).
>
> We're actively monitoring crash reports via our analytics and will address this in the next update. Thank you for helping us improve Tendril.

---

## Template 2 — "Subscription unclear / billing surprise"

**Trigger:** 1-2 star review about unexpected charges, unclear pricing, or trial confusion

> We appreciate your feedback and understand the frustration. Tendril Pro subscriptions include a free trial (3 days for monthly, 1 week for annual), and we show the full pricing on the paywall before any purchase.
>
> If you were charged unexpectedly, you can manage or cancel your subscription anytime in Settings > Apple ID > Subscriptions. Apple also offers refund requests at reportaproblem.apple.com.
>
> We've recently improved our paywall to show clearer pricing information and trial duration. If you have any questions, please reach out at theknack2020@gmail.com — we're happy to help.

---

## Template 3 — "Missing feature X"

**Trigger:** 3-4 star review requesting a specific feature

> Thanks for the kind words and the feature suggestion! We love hearing what would make Tendril more useful for you.
>
> [Feature X] is something we've been considering, and your feedback helps us prioritize. We can't promise a timeline, but it's on our radar.
>
> In the meantime, you might find [workaround/existing feature] helpful for a similar workflow. If you'd like to share more details about how you'd use [Feature X], we'd love to hear from you at theknack2020@gmail.com.

---

## Template 4 — "Sync issues (Watch / iCloud)"

**Trigger:** review mentioning data not syncing between devices or Watch

> Thank you for reporting this sync issue. Tendril uses iCloud (CloudKit) to keep your habits in sync across your Apple devices, and we know how important it is that this works reliably.
>
> A few things to check: (1) Make sure iCloud is enabled for Tendril in Settings > Apple ID > iCloud > Apps Using iCloud. (2) Both devices should be on Wi-Fi. (3) Try force-quitting and reopening the app on both devices.
>
> If the issue persists, please email us at theknack2020@gmail.com with your device models and iOS/watchOS versions. We'll investigate and include any fix in our next update.

---

## Template 5 — "Too many notifications / notification spam"

**Trigger:** review complaining about notification frequency

> Thanks for the feedback — we hear you. Tendril 2.0 introduced five notification types (daily reminders, streak-at-risk alerts, achievement celebrations, lapsed-user nudges, and weekly review prompts), and we understand that's more than some users want.
>
> You can control each notification type individually in Settings > Notifications. Toggle off any category you don't need — the app remembers your preferences.
>
> We appreciate you trying Tendril, and we'll keep refining the notification experience based on feedback like yours.

---

## Template 6 — "Love it / 5 stars" (positive review response)

**Trigger:** 4-5 star review with positive sentiment

> Thank you so much! Reviews like yours make the solo development journey worth it. We're glad the zen garden metaphor resonates with you.
>
> If you have any feature ideas or things that could make Tendril even better, we're always listening at theknack2020@gmail.com. Enjoy growing your garden!

---

## Usage notes

- Respond within **48 hours** of a 1-2 star review (per CLAUDE.md ASO rules)
- For 4-5 star reviews, respond within **1 week** (gratitude, not urgency)
- Always include the **email** (theknack2020@gmail.com) for follow-up
- Never be defensive; always acknowledge the user's experience first
- Personalize the "Connect" section with specifics from the user's review
- Use `asc reviews respond --review-id "<ID>" --response "<TEXT>"` to post
- Check for new reviews: `asc reviews --app 6760949423 --stars 1 --sort -createdDate --limit 10`

---

**Next action:** Monitor reviews after v2.0.0 launch via `asc reviews --app 6760949423`. Respond to 1-2 star reviews within 48 hours using these templates as a base.
