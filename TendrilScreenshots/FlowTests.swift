import XCTest

/// Lightweight UI flow tests that exercise the main navigation paths of the
/// Tendril app. These are best-effort smoke checks — they share the
/// TendrilScreenshots UI test target so the screenshot pipeline stays the
/// single source of truth for UI automation. If these become flaky they can
/// be individually disabled without impacting the screenshot tests.
@MainActor
final class FlowTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// Launches the app in demo mode and verifies the primary tab bar is
    /// reachable. This acts as a smoke check that the first-run experience
    /// has either been skipped or transitioned into the main app.
    func testLaunch_tabBarIsReachable() {
        let app = XCUIApplication()
        app.launchArguments = ["-DEMO_MODE", "YES"]
        app.launch()

        // Wait for the root UI to settle. The Tendril tab bar exposes "Stats"
        // and "Settings" buttons which are our stable landmarks.
        let statsTab = app.tabBars.buttons["Stats"]
        let settingsTab = app.tabBars.buttons["Settings"]

        let tabBarAppeared = statsTab.waitForExistence(timeout: 10)
            || settingsTab.waitForExistence(timeout: 2)
        XCTAssertTrue(
            tabBarAppeared,
            "Main tab bar should appear within 10s of launch (onboarding should auto-skip in demo mode)"
        )
    }

    /// Navigates to the Settings tab and confirms the tab loads without
    /// crashing. This is a thin smoke test over the Settings screen which
    /// hosts the Upgrade / paywall entry point.
    func testSettingsTab_loadsWithoutCrash() {
        let app = XCUIApplication()
        app.launchArguments = ["-DEMO_MODE", "YES"]
        app.launch()

        let settingsTab = app.tabBars.buttons["Settings"]
        guard settingsTab.waitForExistence(timeout: 10) else {
            XCTFail("Settings tab did not appear within 10s of launch")
            return
        }

        settingsTab.tap()

        // After tapping Settings, the Settings screen should host at least one
        // hit-testable static text. We don't assert on a specific string
        // because copy is still churning in v2.0.0 — the important property
        // is that the tab survives a tap without crashing.
        let staticTextExists = app.staticTexts.firstMatch.waitForExistence(timeout: 5)
        XCTAssertTrue(
            staticTextExists,
            "Settings view should render at least one static text element after tap"
        )
    }
}
