# S01: Zen Garden Companion

**Goal:** A visual zen garden that grows from bare soil through 4 stages based on user's habit consistency. The garden is the emotional anchor.
**Demo:** User with 80% consistency sees a lush garden with stone path, plants, and a small tree. New user sees bare soil with a single seedling.

## Must-Haves

- Garden growth calculation from habit consistency data
- 4 visual stages: bare (0-25%), sprouting (25-50%), growing (50-75%), flourishing (75-100%)
- Smooth transitions between stages
- Garden visible on Today tab (compact) and as full-screen view
- Garden reacts to today's check-ins (subtle bloom animation on completion)

## Verification

- Build succeeds
- Garden shows correct stage for different consistency levels
- Completing a habit triggers subtle garden animation
- Garden view renders smoothly at 60fps

## Tasks

- [x] **T01: Garden growth engine + view** `est:1h30m`
  - Why: Core visual differentiator — the garden IS the retention hook
  - Files: `Views/Garden/GardenView.swift`, `Views/Garden/GardenElements.swift`, `Services/GardenCalculator.swift`
  - Do: Calculate garden level from overall consistency. Build GardenView with layered SwiftUI shapes (ground, stones, plants, tree). 4 stages with distinct visuals. Compact mode for Today tab header. Full-screen mode for dedicated view. Animate transitions between states. Add bloom particle effect when habit completed.
  - Verify: Build succeeds. Garden renders in preview for all 4 stages.
  - Done when: Garden visually evolves based on consistency and animates on habit completion

- [x] **T02: Integrate garden into app** `est:30m`
  - Why: Garden needs to be visible and prominent without disrupting existing flow
  - Files: `Views/TodayView.swift`, `ContentView.swift`
  - Do: Add compact GardenView as header in TodayView (above habit list). Add garden icon to tab bar or as a tap-to-expand on the header. Pass habit data to garden for live calculation. Ensure garden updates when habits are completed.
  - Verify: Garden appears at top of Today view. Completing habit makes garden react.
  - Done when: Garden integrated, responds to user actions, doesn't block habit list

## Files Likely Touched

- `Tendril/Views/Garden/GardenView.swift` (new)
- `Tendril/Views/Garden/GardenElements.swift` (new)
- `Tendril/Services/GardenCalculator.swift` (new)
- `Tendril/Views/TodayView.swift`
