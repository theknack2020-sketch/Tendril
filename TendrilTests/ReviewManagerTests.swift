import Foundation
@testable import Tendril
import Testing

/// Unit tests for ``ReviewManager`` that exercise the gate logic without
/// triggering the real StoreKit review prompt. Each test creates its own
/// isolated `UserDefaults` suite so the production `.standard` defaults are
/// never touched.
@MainActor
struct ReviewManagerTests {
    private let defaults: UserDefaults
    private let suiteName: String

    init() {
        suiteName = "tendril.tests.review.\(UUID().uuidString)"
        // Force-unwrapping is safe here — UserDefaults(suiteName:) only
        // returns nil for the reserved `globalDomain` / nil names, neither of
        // which we pass. The guard keeps Swift 6 strict mode happy without
        // leaking the optional into every test.
        guard let suite = UserDefaults(suiteName: suiteName) else {
            fatalError("Could not create test defaults suite \(suiteName)")
        }
        defaults = suite
    }

    // MARK: - Helpers

    private func makeManager() -> ReviewManager {
        ReviewManager(defaults: defaults)
    }

    private func secondsAgo(days: Double) -> TimeInterval {
        Date().timeIntervalSince1970 - days * ReviewManager.secondsPerDay
    }

    /// Clean up the isolated suite after each test. Swift Testing invokes
    /// `deinit` after every `@Test` because each test gets its own suite
    /// instance.
    func cleanUp() {
        defaults.removePersistentDomain(forName: suiteName)
    }

    // MARK: - Gate failures

    @Test("New user with zero positive actions is not prompted")
    func newUserNotPrompted() {
        let manager = makeManager()
        let now = Date().timeIntervalSince1970
        #expect(manager.shouldPrompt(now: now, currentVersion: "2.0.0") == false)
        cleanUp()
    }

    @Test("Three positive actions within install window does not prompt")
    func withinInstallWindowNotPrompted() {
        // First launch recorded now, 3 actions logged immediately.
        defaults.set(Date().timeIntervalSince1970, forKey: ReviewManager.TestKeys.firstLaunchDate)
        defaults.set(3, forKey: ReviewManager.TestKeys.positiveActionCount)

        let manager = makeManager()
        #expect(
            manager.shouldPrompt(
                now: Date().timeIntervalSince1970,
                currentVersion: "2.0.0"
            ) == false
        )
        cleanUp()
    }

    @Test("Same version as last prompt is not re-prompted")
    func sameVersionNotPrompted() {
        defaults.set(secondsAgo(days: 10), forKey: ReviewManager.TestKeys.firstLaunchDate)
        defaults.set(5, forKey: ReviewManager.TestKeys.positiveActionCount)
        defaults.set("2.0.0", forKey: ReviewManager.TestKeys.lastPromptVersion)
        defaults.set(
            secondsAgo(days: 200),
            forKey: ReviewManager.TestKeys.lastPromptDate
        )

        let manager = makeManager()
        #expect(
            manager.shouldPrompt(
                now: Date().timeIntervalSince1970,
                currentVersion: "2.0.0"
            ) == false
        )
        cleanUp()
    }

    @Test("Within 120-day cooldown does not prompt even on new version")
    func withinCooldownNotPrompted() {
        defaults.set(secondsAgo(days: 30), forKey: ReviewManager.TestKeys.firstLaunchDate)
        defaults.set(5, forKey: ReviewManager.TestKeys.positiveActionCount)
        defaults.set("1.9.0", forKey: ReviewManager.TestKeys.lastPromptVersion)
        defaults.set(
            secondsAgo(days: 30), // only 30 days since last prompt
            forKey: ReviewManager.TestKeys.lastPromptDate
        )

        let manager = makeManager()
        #expect(
            manager.shouldPrompt(
                now: Date().timeIntervalSince1970,
                currentVersion: "2.0.0"
            ) == false
        )
        cleanUp()
    }

    // MARK: - Gate success

    @Test("All gates pass on a fresh install after 3 days and 3 actions")
    func allGatesPassOnFreshInstall() {
        defaults.set(secondsAgo(days: 5), forKey: ReviewManager.TestKeys.firstLaunchDate)
        defaults.set(3, forKey: ReviewManager.TestKeys.positiveActionCount)
        // No previous prompt yet: lastPromptVersion empty, lastPromptDate 0.

        let manager = makeManager()
        #expect(
            manager.shouldPrompt(
                now: Date().timeIntervalSince1970,
                currentVersion: "2.0.0"
            ) == true
        )
        cleanUp()
    }

    @Test("New version after cooldown passes the gate")
    func newVersionAfterCooldownPasses() {
        defaults.set(secondsAgo(days: 400), forKey: ReviewManager.TestKeys.firstLaunchDate)
        defaults.set(10, forKey: ReviewManager.TestKeys.positiveActionCount)
        defaults.set("1.9.0", forKey: ReviewManager.TestKeys.lastPromptVersion)
        defaults.set(
            secondsAgo(days: 150),
            forKey: ReviewManager.TestKeys.lastPromptDate
        )

        let manager = makeManager()
        #expect(
            manager.shouldPrompt(
                now: Date().timeIntervalSince1970,
                currentVersion: "2.0.0"
            ) == true
        )
        cleanUp()
    }

    // MARK: - Init side effect

    @Test("Initializer stamps firstLaunchDate on a fresh UserDefaults suite")
    func initStampsFirstLaunchDate() {
        _ = makeManager()
        let stamped = defaults.double(forKey: ReviewManager.TestKeys.firstLaunchDate)
        #expect(stamped > 0)
        cleanUp()
    }

    @Test("Initializer does not overwrite existing firstLaunchDate")
    func initPreservesExistingFirstLaunchDate() {
        let seeded = secondsAgo(days: 42)
        defaults.set(seeded, forKey: ReviewManager.TestKeys.firstLaunchDate)

        _ = makeManager()
        let stamped = defaults.double(forKey: ReviewManager.TestKeys.firstLaunchDate)
        #expect(stamped == seeded)
        cleanUp()
    }
}
