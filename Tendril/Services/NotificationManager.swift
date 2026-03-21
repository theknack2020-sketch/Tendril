import Foundation
import UserNotifications
import SwiftData

@Observable
final class NotificationManager: @unchecked Sendable {
    static let shared = NotificationManager()

    var isAuthorized = false
    var reminderEnabled = true
    var reminderTime: DateComponents = {
        var components = DateComponents()
        components.hour = 8
        components.minute = 0
        return components
    }()

    private let notificationCenter = UNUserNotificationCenter.current()
    private let reminderIdentifier = "tendril.daily.reminder"

    private init() {
        Task { await checkAuthorization() }
    }

    // MARK: - Authorization

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await notificationCenter.requestAuthorization(options: [.alert, .badge, .sound])
            await MainActor.run { isAuthorized = granted }
            if granted { await scheduleReminder() }
            return granted
        } catch {
            return false
        }
    }

    func checkAuthorization() async {
        let settings = await notificationCenter.notificationSettings()
        await MainActor.run {
            isAuthorized = settings.authorizationStatus == .authorized
        }
    }

    // MARK: - Scheduling

    func scheduleReminder() async {
        guard reminderEnabled else {
            cancelReminder()
            return
        }

        cancelReminder()

        let content = UNMutableNotificationContent()
        content.title = "Tendril"
        content.body = "Your habits are waiting for you today 🌱"
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: reminderTime, repeats: true)
        let request = UNNotificationRequest(identifier: reminderIdentifier, content: content, trigger: trigger)

        try? await notificationCenter.add(request)
    }

    func cancelReminder() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [reminderIdentifier])
    }

    func updateReminderTime(hour: Int, minute: Int) async {
        reminderTime.hour = hour
        reminderTime.minute = minute
        await scheduleReminder()
    }
}
