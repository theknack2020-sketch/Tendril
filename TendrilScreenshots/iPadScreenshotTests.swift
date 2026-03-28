import XCTest

@MainActor
final class iPadScreenshotTests: XCTestCase {
    
    override func setUp() async throws {
        continueAfterFailure = false
    }
    
    func test01_iPadToday() {
        let app = XCUIApplication()
        app.launchArguments = ["-DEMO_MODE", "YES"]
        app.launch()
        sleep(3)
        
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "ipad_01_today"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
    
    func test02_iPadStats() {
        let app = XCUIApplication()
        app.launchArguments = ["-DEMO_MODE", "YES"]
        app.launch()
        sleep(2)
        
        // iPad uses top tab bar, not bottom - try different selectors
        let statsButton = app.buttons["Stats"]
        if statsButton.waitForExistence(timeout: 3) {
            statsButton.tap()
        } else {
            // Try tab bar buttons
            let tabBars = app.tabBars
            if tabBars.buttons["Stats"].exists {
                tabBars.buttons["Stats"].tap()
            }
        }
        sleep(2)
        
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "ipad_02_stats"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
    
    func test03_iPadSettings() {
        let app = XCUIApplication()
        app.launchArguments = ["-DEMO_MODE", "YES"]
        app.launch()
        sleep(2)
        
        let settingsButton = app.buttons["Settings"]
        if settingsButton.waitForExistence(timeout: 3) {
            settingsButton.tap()
        } else {
            let tabBars = app.tabBars
            if tabBars.buttons["Settings"].exists {
                tabBars.buttons["Settings"].tap()
            }
        }
        sleep(2)
        
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "ipad_03_settings"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
