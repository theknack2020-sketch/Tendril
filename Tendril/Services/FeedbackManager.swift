import UIKit

@MainActor
final class FeedbackManager {
    static let shared = FeedbackManager()

    private(set) var isEnabled: Bool = UserDefaults.standard.object(forKey: "hapticsEnabled") as? Bool ?? true

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let softImpact = UIImpactFeedbackGenerator(style: .soft)
    private let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private let notification = UINotificationFeedbackGenerator()
    private let selectionGen = UISelectionFeedbackGenerator()

    private init() {
        lightImpact.prepare()
        mediumImpact.prepare()
        softImpact.prepare()
    }

    // MARK: - Toggle

    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: "hapticsEnabled")
    }

    // MARK: - Habit Lifecycle

    /// Habit completion — satisfying double tap pattern
    func completionHaptic() {
        guard isEnabled else { return }
        mediumImpact.impactOccurred(intensity: 0.7)
        Task {
            try? await Task.sleep(for: .milliseconds(100))
            lightImpact.impactOccurred(intensity: 0.4)
        }
    }

    /// Habit uncomplete — subtle single tap
    func uncompleteHaptic() {
        guard isEnabled else { return }
        lightImpact.impactOccurred(intensity: 0.3)
    }

    /// All habits done for today — big celebration
    func allDoneHaptic() {
        guard isEnabled else { return }
        notification.notificationOccurred(.success)
    }

    /// Streak milestone (every 7 days)
    func streakMilestoneHaptic() {
        guard isEnabled else { return }
        heavyImpact.impactOccurred(intensity: 1.0)
        Task {
            try? await Task.sleep(for: .milliseconds(80))
            mediumImpact.impactOccurred(intensity: 0.6)
            try? await Task.sleep(for: .milliseconds(80))
            lightImpact.impactOccurred(intensity: 0.3)
        }
    }

    // MARK: - Navigation & Selection

    /// Tab change or segment switch
    func tabSwitch() {
        guard isEnabled else { return }
        selectionGen.selectionChanged()
    }

    /// Generic selection change (toggle, picker, etc.)
    func selection() {
        guard isEnabled else { return }
        selectionGen.selectionChanged()
    }

    // MARK: - Actions

    /// Save / add operation succeeded
    func saveSuccess() {
        guard isEnabled else { return }
        notification.notificationOccurred(.success)
    }

    /// Delete / destructive action warning
    func deleteWarning() {
        guard isEnabled else { return }
        notification.notificationOccurred(.warning)
    }

    /// Error / invalid action
    func error() {
        guard isEnabled else { return }
        notification.notificationOccurred(.error)
    }

    /// Celebration — achievement unlocked, perfect week, etc.
    func celebrate() {
        guard isEnabled else { return }
        heavyImpact.impactOccurred(intensity: 0.9)
        Task {
            try? await Task.sleep(for: .milliseconds(100))
            rigidImpact.impactOccurred(intensity: 0.7)
            try? await Task.sleep(for: .milliseconds(100))
            mediumImpact.impactOccurred(intensity: 0.5)
        }
    }

    // MARK: - UI Feedback

    /// Card or button press feedback — soft and immediate
    func cardPress() {
        guard isEnabled else { return }
        softImpact.impactOccurred(intensity: 0.5)
    }

    /// Button tap — light tactile
    func buttonTap() {
        guard isEnabled else { return }
        lightImpact.impactOccurred(intensity: 0.6)
    }

    /// Light feedback for minor interactions (sheet present, expand, etc.)
    func light() {
        guard isEnabled else { return }
        lightImpact.impactOccurred(intensity: 0.4)
    }

    /// Medium feedback for moderate interactions
    func medium() {
        guard isEnabled else { return }
        mediumImpact.impactOccurred(intensity: 0.6)
    }

    /// Sheet / modal presented
    func sheetPresent() {
        guard isEnabled else { return }
        softImpact.impactOccurred(intensity: 0.4)
    }

    /// Swipe action triggered
    func swipeAction() {
        guard isEnabled else { return }
        rigidImpact.impactOccurred(intensity: 0.5)
    }

    /// Onboarding page change
    func pageChange() {
        guard isEnabled else { return }
        lightImpact.impactOccurred(intensity: 0.5)
    }

    /// Purchase confirmation
    func purchaseSuccess() {
        guard isEnabled else { return }
        notification.notificationOccurred(.success)
        Task {
            try? await Task.sleep(for: .milliseconds(200))
            heavyImpact.impactOccurred(intensity: 0.8)
        }
    }
}
