# S03: Design Polish & Animations

**Goal:** Transform the functional app into a premium-feeling experience with refined design, smooth animations, and cohesive branding.
**Demo:** Check-off animation is satisfying and smooth. App has consistent typography, spacing, and a distinct visual identity that feels premium — not generic SwiftUI.

## Must-Haves

- Design system: color palette, typography scale, spacing constants
- Satisfying check-off animation (the most important micro-interaction)
- App icon
- Theme support (light/dark + optional accent colors)
- Consistent component styling across all views
- Empty states with character

## Verification

- Check-off animation plays smoothly at 60fps — no dropped frames
- Light and dark mode both look polished
- Typography hierarchy is clear and consistent
- App icon renders correctly at all sizes
- Overall feel: "this is a premium app" — not stock SwiftUI

## Tasks

- [x] **T01: Design system foundation** `est:45m`
  - Why: Every view needs consistent styling — build once, use everywhere
  - Files: `Design/TendrilTheme.swift`, `Design/Colors.swift`, `Design/Typography.swift`
  - Do: Define color palette (earth tones: sage green, warm stone, soft cream — nature/growth theme). Typography scale using system fonts with custom weights. Spacing constants (4pt grid). Reusable ViewModifiers for cards, buttons, section headers. Dark mode variants for all colors.
  - Verify: Import theme in any view, colors/fonts apply correctly in both light/dark
  - Done when: Complete design system with light + dark mode support

- [x] **T02: Check-off animation** `est:45m`
  - Why: This is THE micro-interaction users do 10+ times daily — it must feel great
  - Files: `Views/HabitRowView.swift`, `Animations/CheckAnimation.swift`
  - Do: Circle fills with color on tap (spring animation). Subtle scale bounce on the row. Gentle haptic feedback (UIImpactFeedbackGenerator, .light). Optional: particles or ripple effect on completion. Undo: circle empties with reverse animation. Test at 60fps — no jank.
  - Verify: Record screen, verify smooth 60fps animation. Haptic fires on tap.
  - Done when: Check-off feels satisfying — spring + haptic + visual feedback

- [x] **T03: App icon & branding** `est:30m`
  - Why: First impression on home screen and App Store
  - Files: `Assets.xcassets/AppIcon`, `Views/Components/TendrilLogo.swift`
  - Do: Design app icon: abstract tendril/vine growing upward, earth-tone palette, clean and modern. Generate all required sizes. Create in-app logo/wordmark for onboarding. Ensure icon looks distinct at small sizes (no fine detail).
  - Verify: Icon renders correctly on home screen and in Settings
  - Done when: App icon is distinctive, readable at all sizes, matches brand

- [x] **T04: Polish all views** `est:1h`
  - Why: Consistency across every screen makes the premium feel
  - Files: All view files
  - Do: Apply design system to Today view, Stats view, Add Habit sheet, Settings. Refine spacing, alignment, section headers. Add subtle transitions between views. Empty states with friendly copy and illustration/icon. Navigation bar styling. Consistent card/list styling.
  - Verify: Walk through every screen — consistent feel, no stock SwiftUI defaults visible
  - Done when: Every screen uses the design system, no jarring inconsistencies

## Files Likely Touched

- `Tendril/Design/TendrilTheme.swift`
- `Tendril/Design/Colors.swift`
- `Tendril/Design/Typography.swift`
- `Tendril/Animations/CheckAnimation.swift`
- `Tendril/Assets.xcassets/`
- All view files (theme application)
