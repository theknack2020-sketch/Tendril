import Foundation
import OSLog
import StoreKit
import UIKit

/// Positive user action that may trigger an in-app review prompt.
///
/// Enumerates "moment-of-delight" events the app records via
/// `ReviewManager.shared.recordPositiveAction(_:)`. Each call increments a
/// persistent counter and evaluates the gate; the App Store review sheet is
/// only requested when all gates pass.
enum PositiveAction: Equatable {
    case allHabitsDone
    case weeklyReviewCompleted
    case achievementUnlocked
    case streakMilestone(Int)
    case gardenStageUnlocked
    case firstHabitCreated
}

/// Manages in-app review prompts using a positive-action gate.
///
/// Apple's StoreKit throttles `requestReview(in:)` to at most three prompts
/// per 365 days per user, but we layer our own gate on top so users only ever
/// see the sheet during genuinely delightful moments — never after errors,
/// rejections, or crashes.
///
/// Gate (all must pass):
/// 1. At least 3 positive actions recorded
/// 2. At least 3 days since first launch
/// 3. Current app version has not yet shown a prompt
/// 4. At least 120 days since the previous prompt
@MainActor
final class ReviewManager {
    static let shared = ReviewManager()

    // MARK: - Persistence Keys

    private enum Keys {
        static let positiveActionCount = "tendril.review.positiveActionCount"
        static let lastPromptDate = "tendril.review.lastPromptDate"
        static let lastPromptVersion = "tendril.review.lastPromptVersion"
        static let firstLaunchDate = "tendril.review.firstLaunchDate"
    }

    // MARK: - Gate Tuning

    static let minPositiveActions = 3
    static let minDaysSinceInstall: Double = 3
    static let minDaysSinceLastPrompt: Double = 120
    static let secondsPerDay: Double = 86400

    // MARK: - Dependencies

    private let defaults: UserDefaults
    private let logger = Logger(subsystem: "com.ufuk.tendril", category: "review")

    // MARK: - Init

    /// Designated initializer. Accepts a custom `UserDefaults` instance so
    /// unit tests can inject an isolated suite and exercise the gate without
    /// polluting the real `standard` defaults. Production code should use
    /// `ReviewManager.shared`.
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        // Stamp first-launch date on the very first run so the "≥ 3 days since
        // install" gate has a baseline to compare against.
        if defaults.double(forKey: Keys.firstLaunchDate) == 0 {
            defaults.set(Date().timeIntervalSince1970, forKey: Keys.firstLaunchDate)
            logger.debug("Stamped firstLaunchDate on first run")
        }
    }

    // MARK: - Public API

    /// Records a positive user action and evaluates whether to prompt for a review.
    ///
    /// Safe to call from anywhere on the main actor. Callers from static
    /// contexts (e.g. `TelemetryService` enum methods) should wrap the call
    /// in `Task { @MainActor in ... }`.
    func recordPositiveAction(_ action: PositiveAction) {
        let newCount = defaults.integer(forKey: Keys.positiveActionCount) + 1
        defaults.set(newCount, forKey: Keys.positiveActionCount)
        logger.debug(
            "Positive action: \(String(describing: action), privacy: .public) (count now \(newCount))"
        )
        evaluateAndPrompt()
    }

    // MARK: - Gate Evaluation

    /// Pure gate evaluation — returns `true` if every gate passes for the
    /// supplied `now` timestamp and `currentVersion`. Isolated from StoreKit
    /// and UIKit so unit tests can drive it with mocked defaults and clocks.
    func shouldPrompt(now: TimeInterval, currentVersion: String) -> Bool {
        let count = defaults.integer(forKey: Keys.positiveActionCount)
        guard count >= Self.minPositiveActions else { return false }

        let firstLaunch = defaults.double(forKey: Keys.firstLaunchDate)
        let daysSinceInstall = (now - firstLaunch) / Self.secondsPerDay
        guard daysSinceInstall >= Self.minDaysSinceInstall else { return false }

        let lastPromptVersion = defaults.string(forKey: Keys.lastPromptVersion) ?? ""
        guard currentVersion != lastPromptVersion else { return false }

        // Apple already throttles to 3/year — this is an additional cooldown
        // so we never stack prompts during a burst of positive events.
        let lastPromptDate = defaults.double(forKey: Keys.lastPromptDate)
        if lastPromptDate > 0 {
            let daysSinceLastPrompt = (now - lastPromptDate) / Self.secondsPerDay
            guard daysSinceLastPrompt >= Self.minDaysSinceLastPrompt else { return false }
        }

        return true
    }

    private func evaluateAndPrompt() {
        let now = Date().timeIntervalSince1970
        let currentVersion = Bundle.main
            .object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        guard shouldPrompt(now: now, currentVersion: currentVersion) else { return }

        // All gates passed — request the review sheet via StoreKit.
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive })
        else {
            logger.notice("No foreground-active UIWindowScene; skipping review prompt")
            return
        }

        SKStoreReviewController.requestReview(in: windowScene)
        defaults.set(now, forKey: Keys.lastPromptDate)
        defaults.set(currentVersion, forKey: Keys.lastPromptVersion)
        logger.info("Review prompt requested for version \(currentVersion, privacy: .public)")
    }
}

// MARK: - Test Support

#if DEBUG
    extension ReviewManager {
        /// Test-only accessor for the persistence keys so unit tests can seed
        /// defaults deterministically without duplicating hard-coded strings.
        enum TestKeys {
            static let positiveActionCount = "tendril.review.positiveActionCount"
            static let lastPromptDate = "tendril.review.lastPromptDate"
            static let lastPromptVersion = "tendril.review.lastPromptVersion"
            static let firstLaunchDate = "tendril.review.firstLaunchDate"
        }
    }
#endif
