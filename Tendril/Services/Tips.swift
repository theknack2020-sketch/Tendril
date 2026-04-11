import SwiftUI
import TipKit

// MARK: - Streak Freeze Tip

/// Appears once a habit has crossed the 7-day streak threshold, teaching the
/// user that streak protection exists so a single missed day does not wipe
/// their progress. The parameter flips to `true` when any visible habit row
/// observes a qualifying streak, and TipKit invalidates the tip automatically
/// once the user has seen it.
struct StreakFreezeTip: Tip {
    @Parameter static var streakUnlocked: Bool = false

    var title: Text {
        Text("Streak protection")
    }

    var message: Text? {
        Text("Your 7-day streak is safe — use a freeze to skip a day without losing progress.")
    }

    var image: Image? {
        Image(systemName: "snowflake")
    }

    var rules: [Rule] {
        #Rule(Self.$streakUnlocked) { $0 == true }
    }
}

// MARK: - Weekly Review Tip

/// Draws attention to the Weekly Review feature once the user has built up
/// enough habit history to make the summary meaningful. Flip
/// `weeklyReviewEligible` to `true` when the user has at least a week of
/// data, and TipKit will invalidate the tip automatically once it has been
/// displayed (or the user opens the review screen themselves).
struct WeeklyReviewTip: Tip {
    @Parameter static var weeklyReviewEligible: Bool = false

    var title: Text {
        Text("See your weekly pattern")
    }

    var message: Text? {
        Text("Your first weekly review is ready — find out which days you showed up.")
    }

    var image: Image? {
        Image(systemName: "sparkles")
    }

    var rules: [Rule] {
        #Rule(Self.$weeklyReviewEligible) { $0 == true }
    }
}

// MARK: - Premium Theme Tip

/// Triggered when a free user taps a locked theme swatch. Gives them the
/// context for the paywall they are about to see instead of an abrupt upsell.
struct PremiumThemeTip: Tip {
    @Parameter static var tappedLocked: Bool = false

    var title: Text {
        Text("Premium themes")
    }

    var message: Text? {
        Text("Unlock 8 garden themes with Tendril Pro.")
    }

    var image: Image? {
        Image(systemName: "paintpalette.fill")
    }

    var rules: [Rule] {
        #Rule(Self.$tappedLocked) { $0 == true }
    }
}

// MARK: - Garden Stage Tip

/// Fires the first time the user's garden transitions to a higher growth
/// stage, explaining what they just unlocked and what keeps the garden
/// blooming.
struct GardenStageTip: Tip {
    @Parameter static var stageUpgraded: Bool = false

    var title: Text {
        Text("Your garden is growing")
    }

    var message: Text? {
        Text("Keep your streaks alive and watch it bloom into its next stage.")
    }

    var image: Image? {
        Image(systemName: "leaf.fill")
    }

    var rules: [Rule] {
        #Rule(Self.$stageUpgraded) { $0 == true }
    }
}

// MARK: - HealthKit Auto-Track Tip

/// Surfaces the hands-free tracking benefit the first time a user picks a
/// HealthKit-linked metric when creating or editing a habit.
struct HealthKitAutoTrackTip: Tip {
    @Parameter static var firstHealthHabit: Bool = false

    var title: Text {
        Text("Hands-free tracking")
    }

    var message: Text? {
        Text("When you link a habit to Apple Health, Tendril auto-completes it when you hit your goal.")
    }

    var image: Image? {
        Image(systemName: "heart.fill")
    }

    var rules: [Rule] {
        #Rule(Self.$firstHealthHabit) { $0 == true }
    }
}
