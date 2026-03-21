# S01: Habit CRUD & Daily Check-in

**Goal:** Working habit tracker with create, complete, delete. Data persists via SwiftData in shared App Group container.
**Demo:** User creates "Meditate" habit, taps to complete it, force-quits app, reopens — habit and completion are still there.

## Must-Haves

- Xcode project with SwiftUI + SwiftData configured
- App Group container for shared data (widget will use this later)
- Habit model: name, icon (SF Symbol), color, frequency, createdAt
- HabitCompletion model: habitId, date, completedAt
- Today view: list of habits with tap-to-complete
- Add/edit habit sheet
- Delete habit (swipe)
- Data persists across app restarts

## Proof Level

- This slice proves: integration (SwiftData + App Group working together)
- Real runtime required: yes (simulator or device)
- Human/UAT required: yes (verify data persistence)

## Verification

- Build and run on iOS 17 simulator — no crashes
- Create 3 habits with different icons/colors
- Complete 2 of them by tapping
- Force quit and reopen — all data intact
- Delete a habit via swipe — it's gone after restart
- `xcodebuild build -scheme Tendril -destination 'platform=iOS Simulator,name=iPhone 16'` succeeds

## Tasks

- [x] **T01: Xcode project scaffold** `est:30m`
  - Why: Foundation for everything. Need SwiftUI app with SwiftData and App Group configured from the start.
  - Files: `Tendril.xcodeproj`, `TendrilApp.swift`, `ContentView.swift`, `Info.plist`
  - Do: Create new Xcode project (SwiftUI, iOS 17+). Add App Group capability (`group.com.tendril.shared`). Configure SwiftData ModelContainer with App Group URL. Set up basic tab view structure (Today, Stats, Settings tabs).
  - Verify: App builds and launches on simulator showing tab bar
  - Done when: Clean build, app launches with 3 empty tabs

- [x] **T02: Data models** `est:30m`
  - Why: Core data layer that everything reads/writes to
  - Files: `Models/Habit.swift`, `Models/HabitCompletion.swift`
  - Do: Create `Habit` model (id UUID, name String, icon String, color String, frequency enum [daily/weekdays/custom], position Int, isArchived Bool, createdAt Date). Create `HabitCompletion` model (id UUID, habit relationship, date Date, completedAt Date). Configure ModelContainer with both models. Ensure container uses App Group shared directory.
  - Verify: App builds with models registered in container
  - Done when: Models compile, container initializes without error

- [x] **T03: Today view with habit list** `est:1h`
  - Why: The main screen users see every day — must work well
  - Files: `Views/TodayView.swift`, `Views/HabitRowView.swift`
  - Do: Query today's habits from SwiftData. Show each habit as a row with icon, name, and completion circle. Tap circle to toggle completion (insert/delete HabitCompletion for today). Show completion state visually (filled vs empty circle). Empty state when no habits exist ("Add your first habit").
  - Verify: Add habits via debug, tap to complete, state toggles correctly
  - Done when: Habits display, tap toggles completion, visual state matches data

- [x] **T04: Add & edit habit sheet** `est:45m`
  - Why: Users need to create and customize their habits
  - Files: `Views/AddHabitView.swift`, `Views/IconPickerView.swift`
  - Do: Modal sheet with name field, icon picker (grid of relevant SF Symbols), color picker (preset palette), frequency selector. Save creates new Habit in SwiftData. Edit mode pre-fills existing values. Validation: name required, max 50 chars.
  - Verify: Create habit from sheet, it appears in Today view. Edit habit, changes persist.
  - Done when: Full create and edit flow works, data persists

- [x] **T05: Delete, reorder, and persistence verification** `est:30m`
  - Why: Complete CRUD + prove data survives app lifecycle
  - Files: `Views/TodayView.swift` (swipe actions, move support)
  - Do: Add swipe-to-delete on habit rows. Add drag-to-reorder (update position field). Test full lifecycle: create → complete → quit → reopen → verify. Test edge cases: complete same habit twice (idempotent), complete on different days.
  - Verify: Delete removes from list and DB. Reorder persists. Data survives force-quit.
  - Done when: All CRUD operations work, data persists across app restarts

## Files Likely Touched

- `Tendril/TendrilApp.swift`
- `Tendril/ContentView.swift`
- `Tendril/Models/Habit.swift`
- `Tendril/Models/HabitCompletion.swift`
- `Tendril/Views/TodayView.swift`
- `Tendril/Views/HabitRowView.swift`
- `Tendril/Views/AddHabitView.swift`
- `Tendril/Views/IconPickerView.swift`
