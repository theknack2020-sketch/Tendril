# S04: Widget & Notifications

**Goal:** Home screen widget showing today's progress + daily push notification at user-chosen time.
**Demo:** Widget on home screen shows "3/5 habits done" with progress ring. At 8:00 AM, user gets "Good morning — 5 habits waiting for you today 🌱"

## Must-Haves

- WidgetKit extension reading from shared App Group SwiftData container
- Small and medium widget sizes
- Progress ring showing today's completion ratio
- Local notification scheduling at user-picked time
- Notification content includes today's habit count

## Verification

- Add widget to home screen — shows correct progress
- Complete a habit in app → widget updates within minutes
- Set notification for 1 min from now → notification arrives
- Change notification time → old one cancelled, new one scheduled
- Disable notifications → no more notifications

## Tasks

- [ ] **T01: Widget extension setup & data access** `est:45m`
  - Why: Widget needs to read habit data from the shared container
  - Files: `TendrilWidget/TendrilWidget.swift`, `TendrilWidget/Provider.swift`
  - Do: Create WidgetKit extension target. Configure same App Group (`group.com.tendril.shared`). Set up TimelineProvider that reads today's habits and completions from shared SwiftData container. Create timeline entries with habit count, completed count, habit names.
  - Verify: Widget target builds, TimelineProvider returns valid entries
  - Done when: Widget extension accesses shared data without errors

- [ ] **T02: Widget UI — small and medium** `est:45m`
  - Why: The widget is ambient awareness — users see progress every time they glance at their phone
  - Files: `TendrilWidget/SmallWidgetView.swift`, `TendrilWidget/MediumWidgetView.swift`
  - Do: Small widget: progress ring (filled arc) + "3/5" count + app icon. Medium widget: progress ring + top 3 habit names with check/uncheck status. Use design system colors. Deep link taps to Today view. Support dark mode.
  - Verify: Both sizes render correctly in widget gallery and on home screen
  - Done when: Both widget sizes show accurate, well-styled progress

- [ ] **T03: Local notifications** `est:45m`
  - Why: Push-enabled users are 65% more likely to return within 30 days
  - Files: `Services/NotificationManager.swift`, `Views/SettingsView.swift`
  - Do: Request notification permission (after first habit completion, not on launch). Schedule daily repeating notification at user-chosen time. Content: "Good morning — N habits waiting for you today 🌱" (or evening variant). Cancel and reschedule when time changes. Toggle to disable entirely. Deep link notification tap to Today view.
  - Verify: Set time to 1 min from now, get notification. Change time, old one doesn't fire.
  - Done when: Notifications arrive on time, respect user preferences, can be disabled

## Files Likely Touched

- `TendrilWidget/` (new extension target)
- `Tendril/Services/NotificationManager.swift`
- `Tendril/Views/SettingsView.swift`
- `Tendril.xcodeproj` (new target configuration)
