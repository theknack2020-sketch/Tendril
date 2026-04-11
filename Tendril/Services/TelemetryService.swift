import Foundation
import OSLog
import TelemetryDeck

private let logger = Logger(subsystem: "com.ufuk.tendril", category: "Telemetry")

enum TelemetryService {
    // MARK: - Init

    private static let _isInitialized = OSAllocatedUnfairLock(initialState: false)

    static var isInitialized: Bool {
        _isInitialized.withLock { $0 }
    }

    static func initialize() {
        guard let appID = Bundle.main.object(forInfoDictionaryKey: "TELEMETRYDECK_APP_ID") as? String,
              !appID.isEmpty,
              !appID.hasPrefix("$(")
        else {
            logger.warning("TelemetryDeck app ID not configured — analytics disabled")
            return
        }

        let config = TelemetryDeck.Config(appID: appID)
        TelemetryDeck.initialize(config: config)
        _isInitialized.withLock { $0 = true }
        logger.info("TelemetryDeck initialized")
    }

    // MARK: - Screen Views

    enum Screen: String {
        case today
        case garden
        case stats
        case settings
        case paywall
        case onboarding
        case addHabit = "add_habit"
        case weeklyReview = "weekly_review"
    }

    static func screenViewed(_ screen: Screen) {
        send("screen_viewed", with: ["screen": screen.rawValue])
    }

    // MARK: - Habit Events

    static func habitCompleted(habitName _: String, streakDays: Int) {
        send("habit_completed", with: [
            "streak_days": "\(streakDays)",
        ])

        // Streak milestones are genuine "delight" moments — feed them to the
        // review gate. Hop to the main actor because ReviewManager is isolated.
        if [7, 14, 30, 60, 100].contains(streakDays) {
            Task { @MainActor in
                ReviewManager.shared.recordPositiveAction(.streakMilestone(streakDays))
            }
        }
    }

    static func habitCreated(icon _: String, hasTimer: Bool, isHealthKit: Bool) {
        send("habit_created", with: [
            "has_timer": "\(hasTimer)",
            "is_healthkit": "\(isHealthKit)",
        ])
    }

    static func habitDeleted() {
        send("habit_deleted")
    }

    // MARK: - Streak Events

    static func streakFreezeUsed(habitName _: String, streakDays: Int) {
        send("streak_freeze_used", with: [
            "streak_days": "\(streakDays)",
        ])
    }

    static func allHabitsCompleted(count: Int) {
        send("all_habits_completed", with: [
            "habit_count": "\(count)",
        ])
    }

    // MARK: - Garden Events

    static func gardenStageChanged(stage: String) {
        send("garden_stage_changed", with: ["stage": stage])
    }

    // MARK: - Achievement Events

    static func achievementUnlocked(id: String, displayName: String? = nil) {
        send("achievement_unlocked", with: ["achievement_id": id])
        Task { @MainActor in
            ReviewManager.shared.recordPositiveAction(.achievementUnlocked)
        }
        // Celebrate the unlock with a local notification so the moment still
        // lands if the user missed the in-app confetti.
        NotificationManager.fireAchievementUnlock(
            achievementName: displayName ?? id,
            achievementID: id
        )
    }

    // MARK: - Subscription Events

    static func paywallViewed(source: String) {
        send("paywall_viewed", with: ["source": source])
    }

    static func purchaseCompleted(productID: String) {
        send("purchase_completed", with: ["product_id": productID])
    }

    static func purchaseFailed(productID: String) {
        send("purchase_failed", with: ["product_id": productID])
    }

    // MARK: - Notification Events

    /// Fired whenever a local notification is successfully scheduled.
    static func notificationScheduled(category: String) {
        send("notification_scheduled", with: ["category": category])
    }

    /// Fired from `willPresent` when a notification is about to surface to
    /// the user while the app is in the foreground. Background deliveries
    /// are not counted here.
    static func notificationFired(category: String) {
        send("notification_fired", with: ["category": category])
    }

    /// Fired when the user interacts with a notification action or taps the
    /// notification body.
    static func notificationActionTaken(category: String, action: String) {
        send("notification_action_taken", with: [
            "category": category,
            "action": action,
        ])
    }

    // MARK: - App Lifecycle

    static func appLaunched() {
        send("app_launched")
    }

    static func onboardingCompleted(firstHabitName: String?) {
        send("onboarding_completed", with: [
            "created_habit": "\(firstHabitName != nil)",
        ])
    }

    // MARK: - Private

    private static func send(_ name: String, with parameters: [String: String] = [:]) {
        guard isInitialized else { return }
        TelemetryDeck.signal(name, parameters: parameters)
    }
}
