import UIKit
import AVFoundation

@MainActor
final class FeedbackManager {
    static let shared = FeedbackManager()

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let notification = UINotificationFeedbackGenerator()
    private let selection = UISelectionFeedbackGenerator()

    private init() {
        lightImpact.prepare()
        mediumImpact.prepare()
    }

    /// Habit completion — satisfying double tap pattern
    func completionHaptic() {
        mediumImpact.impactOccurred(intensity: 0.7)

        Task {
            try? await Task.sleep(for: .milliseconds(100))
            lightImpact.impactOccurred(intensity: 0.4)
        }
    }

    /// Habit uncomplete — subtle single tap
    func uncompleteHaptic() {
        lightImpact.impactOccurred(intensity: 0.3)
    }

    /// All habits done — celebration
    func allDoneHaptic() {
        notification.notificationOccurred(.success)
    }

    /// Streak milestone (every 7 days)
    func streakMilestoneHaptic() {
        heavyImpact.impactOccurred(intensity: 1.0)
        Task {
            try? await Task.sleep(for: .milliseconds(80))
            mediumImpact.impactOccurred(intensity: 0.6)
            try? await Task.sleep(for: .milliseconds(80))
            lightImpact.impactOccurred(intensity: 0.3)
        }
    }

    /// Tab / selection change
    func selectionHaptic() {
        selection.selectionChanged()
    }

    /// Error / invalid action
    func errorHaptic() {
        notification.notificationOccurred(.error)
    }
}
