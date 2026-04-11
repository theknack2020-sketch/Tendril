import Foundation
import OSLog
import SwiftData
import UserNotifications

private let logger = Logger(subsystem: "com.ufuk.tendril", category: "notifications")

// MARK: - Notification Category

/// Granular notification categories exposed to users.
///
/// Each case maps to a separate `UNNotificationCategory` registration and has
/// an independent `@AppStorage` toggle so users can enable or disable any
/// subset in Settings. iOS also shows each category as its own row in the
/// system Notifications preferences for this app.
enum NotificationCategory: String, CaseIterable {
    case dailyReminder
    case streakAtRisk
    case achievementUnlock
    case lapsedReEngage
    case weeklyReviewReady

    /// Identifier used when registering with `UNUserNotificationCenter`.
    var categoryIdentifier: String {
        switch self {
        case .dailyReminder: "TENDRIL_DAILY_REMINDER"
        case .streakAtRisk: "TENDRIL_STREAK_AT_RISK"
        case .achievementUnlock: "TENDRIL_ACHIEVEMENT_UNLOCK"
        case .lapsedReEngage: "TENDRIL_LAPSED_REENGAGE"
        case .weeklyReviewReady: "TENDRIL_WEEKLY_REVIEW"
        }
    }

    /// Default enabled state for new installs.
    var defaultEnabled: Bool {
        switch self {
        case .dailyReminder, .streakAtRisk, .achievementUnlock, .weeklyReviewReady:
            true
        case .lapsedReEngage:
            // Scheduled opportunistically from background transitions; ships
            // enabled so we can gently pull users back.
            true
        }
    }

    /// User-facing name displayed in Settings.
    var displayName: String {
        switch self {
        case .dailyReminder: String(localized: "daily_reminder")
        case .streakAtRisk: String(localized: "notif_streak_at_risk_title")
        case .achievementUnlock: String(localized: "notif_achievement_title")
        case .lapsedReEngage: String(localized: "notif_lapsed_title")
        case .weeklyReviewReady: String(localized: "notif_weekly_review_title")
        }
    }

    /// Short caption explaining the category in Settings.
    var caption: String {
        switch self {
        case .dailyReminder: String(localized: "notification_footer")
        case .streakAtRisk: String(localized: "notif_streak_at_risk_caption")
        case .achievementUnlock: String(localized: "notif_achievement_caption")
        case .lapsedReEngage: String(localized: "notif_lapsed_caption")
        case .weeklyReviewReady: String(localized: "notif_weekly_review_caption")
        }
    }

    /// `@AppStorage` key tracking whether this category is enabled.
    var enabledKey: String {
        "notif.\(rawValue).enabled"
    }
}

// MARK: - Notification Action Identifiers

private enum NotificationActionID {
    static let markComplete = "TENDRIL_ACTION_MARK_COMPLETE"
    static let remindLater = "TENDRIL_ACTION_REMIND_LATER"
    static let dismiss = "TENDRIL_ACTION_DISMISS"
    static let openApp = "TENDRIL_ACTION_OPEN_APP"
}

// MARK: - Scheduled Identifiers

private enum ScheduledID {
    static let dailyReminder = "tendril.daily.reminder"
    static let streakAtRisk = "tendril.streak.at_risk"
    static let weeklyReview = "tendril.weekly.review"
    static let lapsedDay2 = "tendril.lapsed.day2"
    static let lapsedDay7 = "tendril.lapsed.day7"
    static let lapsedDay14 = "tendril.lapsed.day14"

    static let lapsedAll: [String] = [lapsedDay2, lapsedDay7, lapsedDay14]
}

// MARK: - Lapsed Spec

/// File-scoped descriptor for each staged win-back push. Kept out of
/// `NotificationManager` so the class stays within SwiftLint's body length
// MARK: - Factory Helpers

private func makeNotificationAction(
    _ identifier: String,
    _ titleKey: String.LocalizationValue,
    _ options: UNNotificationActionOptions
) -> UNNotificationAction {
    UNNotificationAction(
        identifier: identifier,
        title: String(localized: titleKey),
        options: options
    )
}

private func makeNotificationCategory(
    _ category: NotificationCategory,
    actions: [UNNotificationAction]
) -> UNNotificationCategory {
    UNNotificationCategory(
        identifier: category.categoryIdentifier,
        actions: actions,
        intentIdentifiers: [],
        options: []
    )
}

// MARK: - NotificationManager

@Observable
@MainActor
final class NotificationManager: NSObject {
    static let shared = NotificationManager()

    // MARK: Authorization State

    var isAuthorized = false

    // MARK: Daily Reminder (back-compat)

    /// Observable mirror of the `.dailyReminder` category toggle. Persisted
    /// to `UserDefaults` under `NotificationCategory.dailyReminder.enabledKey`
    /// so iOS Settings and the in-app Settings view stay in sync.
    var reminderEnabled: Bool {
        didSet {
            guard oldValue != reminderEnabled else { return }
            UserDefaults.standard.set(reminderEnabled, forKey: NotificationCategory.dailyReminder.enabledKey)
            Task { await applyCategoryState(.dailyReminder) }
        }
    }

    var reminderTime: DateComponents = {
        var components = DateComponents()
        components.hour = 8
        components.minute = 0
        return components
    }()

    // MARK: Private

    private let notificationCenter = UNUserNotificationCenter.current()

    /// Legacy identifier kept so existing users' scheduled requests can be
    /// cancelled by both the old and new API.
    private let legacyReminderIdentifier = "tendril.daily.reminder"

    override private init() {
        let defaults = UserDefaults.standard
        let key = NotificationCategory.dailyReminder.enabledKey
        if defaults.object(forKey: key) == nil {
            reminderEnabled = NotificationCategory.dailyReminder.defaultEnabled
        } else {
            reminderEnabled = defaults.bool(forKey: key)
        }
        super.init()
        notificationCenter.delegate = self
        registerCategories()
        seedDefaultsIfNeeded()
        Task { await checkAuthorization() }
    }

    // MARK: - Authorization

    /// Requests `.alert + .badge + .sound` authorization. Time-sensitive
    /// interruption level is opt-in per `UNMutableNotificationContent` via
    /// `interruptionLevel = .timeSensitive` and requires the entitlement
    /// `com.apple.developer.usernotifications.time-sensitive` (not requested
    /// at the authorization level since iOS 15).
    func requestAuthorization() async -> Bool {
        do {
            let options: UNAuthorizationOptions = [.alert, .badge, .sound]
            let granted = try await notificationCenter.requestAuthorization(options: options)
            isAuthorized = granted
            if granted {
                await scheduleAllEnabledCategories()
            }
            return granted
        } catch {
            logger.error("Authorization request failed: \(error.localizedDescription, privacy: .public)")
            return false
        }
    }

    func checkAuthorization() async {
        let settings = await notificationCenter.notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    // MARK: - Category Toggles

    func isCategoryEnabled(_ category: NotificationCategory) -> Bool {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: category.enabledKey) == nil {
            return category.defaultEnabled
        }
        return defaults.bool(forKey: category.enabledKey)
    }

    func setCategory(_ category: NotificationCategory, enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: category.enabledKey)
        Task { await applyCategoryState(category) }
    }

    private func seedDefaultsIfNeeded() {
        let defaults = UserDefaults.standard
        for category in NotificationCategory.allCases where defaults.object(forKey: category.enabledKey) == nil {
            defaults.set(category.defaultEnabled, forKey: category.enabledKey)
        }
    }

    /// Schedules every enabled category that has a deterministic trigger.
    /// Lapsed re-engage is handled separately through `scheduleLapsedReEngage()`.
    func scheduleAllEnabledCategories(habits: [Habit] = []) async {
        if isCategoryEnabled(.dailyReminder) {
            await scheduleDailyReminder()
        }
        if isCategoryEnabled(.streakAtRisk) {
            await scheduleStreakAtRisk(habits: habits)
        }
        if isCategoryEnabled(.weeklyReviewReady) {
            await scheduleWeeklyReviewReady()
        }
    }

    private func applyCategoryState(_ category: NotificationCategory) async {
        let enabled = isCategoryEnabled(category)
        switch category {
        case .dailyReminder:
            if enabled { await scheduleDailyReminder() } else { cancelDailyReminder() }
        case .streakAtRisk:
            if enabled { await scheduleStreakAtRisk(habits: []) } else { cancelStreakAtRisk() }
        case .achievementUnlock:
            // Fire-and-forget category; enabling/disabling only affects future
            // `scheduleAchievementUnlock(...)` calls.
            break
        case .lapsedReEngage:
            if !enabled { cancelLapsedReEngage() }
        case .weeklyReviewReady:
            if enabled { await scheduleWeeklyReviewReady() } else { cancelWeeklyReviewReady() }
        }
    }

    // MARK: - Category Registration

    private func registerCategories() {
        let openApp = Self.makeAction(NotificationActionID.openApp, "notif_action_open", [.foreground])
        let streakActions: [UNNotificationAction] = [
            Self.makeAction(NotificationActionID.markComplete, "notif_action_mark_complete", [.authenticationRequired]),
            Self.makeAction(NotificationActionID.remindLater, "notif_action_remind_30", []),
            Self.makeAction(NotificationActionID.dismiss, "notif_action_dismiss", [.destructive]),
        ]

        let categories: [UNNotificationCategory] = [
            Self.makeCategory(.dailyReminder, actions: [openApp]),
            Self.makeCategory(.streakAtRisk, actions: streakActions),
            Self.makeCategory(.achievementUnlock, actions: [openApp]),
            Self.makeCategory(.lapsedReEngage, actions: [openApp]),
            Self.makeCategory(.weeklyReviewReady, actions: [openApp]),
        ]

        notificationCenter.setNotificationCategories(Set(categories))
    }

    private static func makeAction(
        _ identifier: String,
        _ titleKey: String.LocalizationValue,
        _ options: UNNotificationActionOptions
    ) -> UNNotificationAction {
        UNNotificationAction(
            identifier: identifier,
            title: String(localized: titleKey),
            options: options
        )
    }

    private static func makeCategory(
        _ category: NotificationCategory,
        actions: [UNNotificationAction]
    ) -> UNNotificationCategory {
        UNNotificationCategory(
            identifier: category.categoryIdentifier,
            actions: actions,
            intentIdentifiers: [],
            options: []
        )
    }

    // MARK: - Daily Reminder

    func scheduleReminder() async {
        await scheduleDailyReminder()
    }

    func cancelReminder() {
        cancelDailyReminder()
    }

    func updateReminderTime(hour: Int, minute: Int) async {
        reminderTime.hour = hour
        reminderTime.minute = minute
        await scheduleDailyReminder()
    }

    private func scheduleDailyReminder() async {
        guard isCategoryEnabled(.dailyReminder) else {
            cancelDailyReminder()
            return
        }
        cancelDailyReminder()

        let content = UNMutableNotificationContent()
        content.title = "Tendril"
        content.body = String(localized: "notification_body")
        content.sound = .default
        content.categoryIdentifier = NotificationCategory.dailyReminder.categoryIdentifier

        let trigger = UNCalendarNotificationTrigger(dateMatching: reminderTime, repeats: true)
        let request = UNNotificationRequest(
            identifier: ScheduledID.dailyReminder,
            content: content,
            trigger: trigger
        )

        do {
            try await notificationCenter.add(request)
            TelemetryService.notificationScheduled(category: NotificationCategory.dailyReminder.rawValue)
        } catch {
            logger.error("Failed to schedule daily reminder: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func cancelDailyReminder() {
        notificationCenter.removePendingNotificationRequests(
            withIdentifiers: [ScheduledID.dailyReminder, legacyReminderIdentifier]
        )
    }

    // MARK: - Streak At Risk

    /// Schedules a daily repeating prompt at `hour` (default 20:00) warning
    /// users with an active streak to finish their habits. Triggered regardless
    /// of the actual completion state — the body is tailored from the passed
    /// `habits` snapshot and re-schedules happen each time the app becomes
    /// active.
    func scheduleStreakAtRisk(at hour: Int = 20, habits: [Habit]) async {
        guard isCategoryEnabled(.streakAtRisk) else {
            cancelStreakAtRisk()
            return
        }

        // Only fire if at least one habit has a ≥3 day streak AND is not
        // already done for today. We evaluate the snapshot at scheduling time;
        // the notification body references a count rather than a live value.
        let atRiskHabits = habits.filter { !$0.isCompletedToday && $0.currentStreak >= 3 }
        guard !atRiskHabits.isEmpty || habits.isEmpty else {
            // Habits supplied but none qualify — skip scheduling to avoid noise.
            cancelStreakAtRisk()
            return
        }

        cancelStreakAtRisk()

        let content = UNMutableNotificationContent()
        content.title = String(localized: "notif_streak_at_risk_title")
        content.body = Self.streakAtRiskBody(for: atRiskHabits)
        content.sound = .default
        content.categoryIdentifier = NotificationCategory.streakAtRisk.categoryIdentifier
        if #available(iOS 15.0, *) {
            content.interruptionLevel = .timeSensitive
        }
        if let topHabit = atRiskHabits.first {
            content.userInfo = [
                "habitID": topHabit.id.uuidString,
                "streak": topHabit.currentStreak,
            ]
        }

        var components = DateComponents()
        components.hour = hour
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: ScheduledID.streakAtRisk,
            content: content,
            trigger: trigger
        )

        do {
            try await notificationCenter.add(request)
            TelemetryService.notificationScheduled(category: NotificationCategory.streakAtRisk.rawValue)
        } catch {
            logger.error("Failed to schedule streak-at-risk: \(error.localizedDescription, privacy: .public)")
        }
    }

    func cancelStreakAtRisk() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [ScheduledID.streakAtRisk])
    }

    private static func streakAtRiskBody(for habits: [Habit]) -> String {
        if habits.isEmpty {
            return String(localized: "notif_streak_at_risk_generic_body")
        }
        if habits.count == 1, let first = habits.first {
            let format = String(localized: "notif_streak_at_risk_body_single")
            return String(format: format, first.currentStreak, first.name)
        }
        let top = habits.max(by: { $0.currentStreak < $1.currentStreak })?.currentStreak ?? 0
        let format = String(localized: "notif_streak_at_risk_body_multi")
        return String(format: format, habits.count, top)
    }

    // MARK: - Achievement Unlock

    /// Fires an immediate (1s) notification celebrating an achievement unlock.
    /// Safe to call from any actor — hops to the main actor internally.
    nonisolated static func fireAchievementUnlock(achievementName: String, achievementID: String? = nil) {
        Task { @MainActor in
            await NotificationManager.shared.scheduleAchievementUnlock(
                achievementName: achievementName,
                achievementID: achievementID
            )
        }
    }

    func scheduleAchievementUnlock(achievementName: String, achievementID: String? = nil) async {
        guard isCategoryEnabled(.achievementUnlock) else { return }
        guard isAuthorized else { return }

        let content = UNMutableNotificationContent()
        content.title = String(localized: "notif_achievement_title")
        let format = String(localized: "notif_achievement_body")
        content.body = String(format: format, achievementName)
        content.sound = .default
        content.categoryIdentifier = NotificationCategory.achievementUnlock.categoryIdentifier
        content.userInfo = [
            "deepLink": "tendril://stats/achievements",
            "achievementID": achievementID ?? achievementName,
        ]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "tendril.achievement.\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )

        do {
            try await notificationCenter.add(request)
            TelemetryService.notificationScheduled(category: NotificationCategory.achievementUnlock.rawValue)
        } catch {
            logger.error("Failed to schedule achievement: \(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: - Lapsed Re-Engage

    private struct LapsedSpec {
        let id: String
        let days: Int
        let localizationKey: String
    }

    private static let lapsedSpecs: [LapsedSpec] = [
        // gitleaks:allow — localization key, not a secret (entropy false-positive)
        LapsedSpec(id: ScheduledID.lapsedDay2, days: 2, localizationKey: "notif_lapsed_day2"),
        // gitleaks:allow — localization key, not a secret
        LapsedSpec(id: ScheduledID.lapsedDay7, days: 7, localizationKey: "notif_lapsed_day7"),
        // gitleaks:allow — localization key, not a secret
        LapsedSpec(id: ScheduledID.lapsedDay14, days: 14, localizationKey: "notif_lapsed_day14"),
    ]

    /// Schedules 3 staged win-back notifications at 2 / 7 / 14 days from now.
    /// Each is an independent `UNTimeIntervalNotificationTrigger` so cancelling
    /// on app launch via `cancelLapsedReEngage()` wipes them atomically.
    func scheduleLapsedReEngage() async {
        guard isCategoryEnabled(.lapsedReEngage) else {
            cancelLapsedReEngage()
            return
        }

        cancelLapsedReEngage()

        for spec in Self.lapsedSpecs {
            await addLapsedRequest(spec)
        }

        TelemetryService.notificationScheduled(category: NotificationCategory.lapsedReEngage.rawValue)
    }

    private func addLapsedRequest(_ spec: LapsedSpec) async {
        let day: TimeInterval = 24 * 60 * 60
        let content = UNMutableNotificationContent()
        content.title = "Tendril"
        content.body = String(localized: String.LocalizationValue(spec.localizationKey))
        content.sound = .default
        content.categoryIdentifier = NotificationCategory.lapsedReEngage.categoryIdentifier
        content.userInfo = [
            "deepLink": "tendril://today",
            "lapsedDay": spec.days,
        ]

        let interval = day * Double(spec.days)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: spec.id, content: content, trigger: trigger)
        do {
            try await notificationCenter.add(request)
        } catch {
            let message = error.localizedDescription
            logger.error("Failed to schedule lapsed day \(spec.days, privacy: .public): \(message, privacy: .public)")
        }
    }

    func cancelLapsedReEngage() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: ScheduledID.lapsedAll)
    }

    // MARK: - Weekly Review Ready

    /// Schedules a weekly recurring prompt (default Sunday 19:00) that opens
    /// the Weekly Review flow. `weekday` follows `Calendar.Component.weekday`
    /// where `1` = Sunday.
    func scheduleWeeklyReviewReady(at hour: Int = 19, weekday: Int = 1) async {
        guard isCategoryEnabled(.weeklyReviewReady) else {
            cancelWeeklyReviewReady()
            return
        }
        cancelWeeklyReviewReady()

        let content = UNMutableNotificationContent()
        content.title = String(localized: "notif_weekly_review_title")
        content.body = String(localized: "notif_weekly_review_body")
        content.sound = .default
        content.categoryIdentifier = NotificationCategory.weeklyReviewReady.categoryIdentifier
        content.userInfo = [
            "deepLink": "tendril://weekly-review",
        ]

        var components = DateComponents()
        components.weekday = weekday
        components.hour = hour
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: ScheduledID.weeklyReview,
            content: content,
            trigger: trigger
        )

        do {
            try await notificationCenter.add(request)
            TelemetryService.notificationScheduled(category: NotificationCategory.weeklyReviewReady.rawValue)
        } catch {
            logger.error("Failed to schedule weekly review: \(error.localizedDescription, privacy: .public)")
        }
    }

    func cancelWeeklyReviewReady() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [ScheduledID.weeklyReview])
    }

    // MARK: - Re-schedule on Foreground

    /// Called from the app's lifecycle observer when the scene becomes active.
    /// Wipes pending lapsed prompts and refreshes streak-at-risk with the
    /// latest habit snapshot.
    func handleAppDidBecomeActive(habits: [Habit]) async {
        cancelLapsedReEngage()
        if isCategoryEnabled(.streakAtRisk) {
            await scheduleStreakAtRisk(habits: habits)
        }
    }

    /// Called when the scene moves to background. Schedules the win-back
    /// pipeline if enabled.
    func handleAppDidEnterBackground() async {
        if isCategoryEnabled(.lapsedReEngage) {
            await scheduleLapsedReEngage()
        }
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationManager: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        let categoryID = notification.request.content.categoryIdentifier
        if let category = NotificationCategory.allCases.first(where: { $0.categoryIdentifier == categoryID }) {
            TelemetryService.notificationFired(category: category.rawValue)
        }
        return [.banner, .sound, .badge]
    }

    nonisolated func userNotificationCenter(
        _: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let categoryID = response.notification.request.content.categoryIdentifier
        let actionID = response.actionIdentifier
        // Extract only the Sendable scalar we actually need before crossing
        // the actor boundary. The full `userInfo: [AnyHashable: Any]` is not
        // Sendable, so we cannot pass it through to a `@MainActor` method.
        let habitID = response.notification.request.content.userInfo["habitID"] as? String
        let category = NotificationCategory.allCases.first { $0.categoryIdentifier == categoryID }

        if let category {
            TelemetryService.notificationActionTaken(
                category: category.rawValue,
                action: Self.analyticsAction(for: actionID)
            )
        }

        await Self.handleAction(
            actionID: actionID,
            category: category,
            habitID: habitID
        )
    }

    private nonisolated static func analyticsAction(for actionID: String) -> String {
        switch actionID {
        case UNNotificationDefaultActionIdentifier: "default_tap"
        case UNNotificationDismissActionIdentifier: "dismiss_system"
        case NotificationActionID.markComplete: "mark_complete"
        case NotificationActionID.remindLater: "remind_later"
        case NotificationActionID.dismiss: "dismiss"
        case NotificationActionID.openApp: "open_app"
        default: actionID
        }
    }

    @MainActor
    private static func handleAction(
        actionID: String,
        category: NotificationCategory?,
        habitID: String?
    ) async {
        switch actionID {
        case NotificationActionID.remindLater:
            await rescheduleStreakReminder(in: 30 * 60, habitID: habitID)
        case NotificationActionID.markComplete:
            await completeHabitFromNotification(habitID: habitID)
        case NotificationActionID.dismiss, UNNotificationDismissActionIdentifier:
            break
        default:
            // Default tap and openApp just bring the app to foreground; deep
            // link routing is handled by TendrilApp's .onOpenURL.
            if let category {
                logger.info("Notification tapped: \(category.rawValue, privacy: .public)")
            }
        }
    }

    @MainActor
    private static func rescheduleStreakReminder(
        in interval: TimeInterval,
        habitID: String?
    ) async {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notif_streak_at_risk_title")
        content.body = String(localized: "notif_streak_at_risk_generic_body")
        content.sound = .default
        content.categoryIdentifier = NotificationCategory.streakAtRisk.categoryIdentifier
        content.interruptionLevel = .timeSensitive
        if let habitID {
            content.userInfo = ["habitID": habitID]
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(
            identifier: "tendril.streak.at_risk.snooze.\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            logger.error("Failed to snooze streak reminder: \(error.localizedDescription, privacy: .public)")
        }
    }

    @MainActor
    private static func completeHabitFromNotification(habitID idString: String?) async {
        guard let idString,
              let habitID = UUID(uuidString: idString)
        else {
            logger.warning("markComplete action missing habitID")
            return
        }

        do {
            let container = try ModelContainer(for: Habit.self, HabitCompletion.self, StreakFreeze.self)
            let context = container.mainContext
            let descriptor = FetchDescriptor<Habit>(predicate: #Predicate { $0.id == habitID })
            guard let habit = try context.fetch(descriptor).first else {
                logger.warning("Habit not found for notification action: \(idString, privacy: .public)")
                return
            }
            if !habit.isCompletedToday {
                habit.toggleCompletion(for: .now, context: context)
                try context.save()
                logger.info("Completed habit from notification: \(habit.name, privacy: .public)")
            }
        } catch {
            logger.error("Failed to complete habit from notification: \(error.localizedDescription, privacy: .public)")
        }
    }
}
