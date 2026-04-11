# Tendril Habits — In-App Events Plan (v2.0.0 era)

**Created:** 2026-04-11 (Phase B3 of v2.0.0 plan)
**Owner:** agent drafts content; user reviews + submits to ASC when v2.0.0 is approved + released
**Status:** DRAFT — do not create in ASC until v2.0.0 is published
**Reference:** `~/.agents/skills/generators/in-app-events/SKILL.md` (Apple In-App Events metadata spec)

---

## Event 1 — Spring Growth Challenge

**Badge type:** Challenge
**Window:** April 15, 2026 → May 15, 2026 (30 days, spans seasonal transition)
**Priority:** Primary event — featured during launch week
**Deep link:** `tendril://today`

### Short description (max 50 chars)
```
Grow a new habit in 30 days.
```
(29 chars)

### Long description (max 120 chars)
```
Plant one new daily habit and water it all April. Your garden flourishes with every streak you keep.
```
(103 chars)

### Image spec (1920 × 1080)
- **Visual:** Stylized zen garden at the "Sprouting" stage, warm spring colors (green #72A170 + cream #FDFBF7 + a hint of cherry-blossom pink #F4C4D0)
- **Foreground:** Small sprout plant with 2 leaves + 1 developing petal tip
- **Background:** Soft radial bloom, hand-drawn ink-wash enso circle
- **Source of truth:** `scripts/generate-promo-images.swift` can be extended with a `.event(.springChallenge)` renderer; alternatively generate via Gemini for a more illustrative feel
- **No text overlay** — Apple adds the localized title separately

### Event name
"Spring Growth Challenge"

### Editorial angle for App Store feature consideration
> A month of intentional growth. Tendril's zen garden metaphor shines in April when users are most motivated by the renewal energy of spring. Privacy-first, no ads, no account — just you and your garden.

---

## Event 2 — Apple Health Week

**Badge type:** New Season / Feature Highlight
**Window:** May 20, 2026 → May 26, 2026 (7 days)
**Priority:** Feature highlight — educational event
**Deep link:** `tendril://settings` (opens Settings → Apple Health section)

### Short description (max 50 chars)
```
Auto-track your health habits.
```
(30 chars)

### Long description (max 120 chars)
```
Link habits to Apple Health and let Tendril complete steps, water, and exercise goals automatically. No manual logging.
```
(118 chars)

### Image spec (1920 × 1080)
- **Visual:** Split composition — left shows an Apple Health-style ring (red/green/blue), right shows a checkmarked habit card with auto-complete indicator
- **Colors:** Apple Health red-orange #FF3B30 + Tendril green #72A170 + neutral cream
- **No text overlay**

### Event name
"Apple Health Week"

### Editorial angle
> Auto-tracking is Tendril's quietest superpower. This event highlights how HealthKit integration turns health metrics into hands-free habit completion — especially compelling for privacy-conscious users who don't want to log data twice.

---

## Event 3 — Garden Milestone

**Badge type:** Special Event
**Window:** On-demand — user-triggered. Triggered the first time a user reaches a 30-day streak (computed from SwiftData completion history)
**Priority:** Personal milestone
**Deep link:** `tendril://garden`

### Short description (max 50 chars)
```
Your garden is flourishing.
```
(27 chars)

### Long description (max 120 chars)
```
30 days of consistency. Your zen garden has transitioned to the Flourishing stage — a visual reward only a few reach.
```
(116 chars)

### Image spec (1920 × 1080)
- **Visual:** Full garden at Flourishing stage — mature plants, blooming flowers, subtle particle glow
- **Colors:** Rich Tendril green palette + gold accents #E8A93B for the "milestone" feeling
- **No text overlay**

### Event name
"Garden Milestone: 30-Day Flourishing"

### Editorial angle
> A personal milestone event, unlike the seasonal ones. Highlights Tendril's emotional reward loop — the garden as a long-term visual artifact of consistency. Differentiates from gamified competitors (Finch, Grit) whose rewards reset frequently.

---

## Event 4 (optional) — World Mental Health Day

**Badge type:** Special Event
**Window:** October 5 → October 14, 2026 (around World Mental Health Day Oct 10)
**Priority:** Seasonal — defer to v2.1+
**Deep link:** `tendril://today`

### Short description (max 50 chars)
```
Build a mindfulness habit this week.
```

### Long description (max 120 chars)
```
Small daily check-ins support mental wellness. Start a mindful minute, meditation, or journaling habit with Tendril.
```

### Image spec (1920 × 1080)
- **Visual:** Person silhouette with a meditation pose + Tendril garden halo
- **Colors:** Soft lavender + Tendril green for a calming mood

---

## Event 5 (optional) — Holiday Reflection

**Badge type:** Special Event
**Window:** December 20, 2026 → January 5, 2027
**Priority:** Ties to the Year-in-Review feature shipped in B4 Worker C
**Deep link:** `tendril://stats` (opens the Year-in-Review card automatically since the date window matches)

### Short description (max 50 chars)
```
Your year in habits is ready.
```

### Long description (max 120 chars)
```
Reflect on the habits you kept, the streaks you built, and the garden you grew. Share your 2026 story with friends.
```

### Image spec (1920 × 1080)
- **Visual:** Garden transitioning from winter (bare) to spring (new growth) with a "2026 → 2027" label motif
- **Colors:** Warm dusk gradient + gold accents

---

## Submission workflow (when ready)

1. Wait for v2.0.0 to be approved + released
2. Generate event images (or use Gemini for richer illustrative imagery)
3. Create events via ASC web interface OR `asc` CLI if available:
   ```bash
   asc events create --app 6760949423 --name "Spring Growth Challenge" --start 2026-04-15 --end 2026-05-15 ...
   ```
4. Submit for Apple review (In-App Events go through their own review process, typically 1–3 days)
5. Events go live on their start date + appear in App Store search + browse surfaces

## Guardrails
- Do NOT create events that reference features not shipped in the current app version
- Do NOT use promotional language about discounts (use Promotional Offers feature instead)
- Image cannot contain text overlays beyond absolute minimum (Apple adds localized name separately)
- Max 4 events scheduled at once per app
- Event scheduling respects Apple's review cycle — don't submit on Friday for a Monday launch

---

**Next action:** After v2.0.0 is approved + released, create Events 1–3 in ASC. Events 4–5 deferred to v2.1.
