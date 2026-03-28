import XCTest

@MainActor
final class ScreenshotTests: XCTestCase {
    
    override func setUp() async throws {
        continueAfterFailure = false
    }
    
    func test01_TodayView() {
        let app = XCUIApplication()
        app.launchArguments = ["-DEMO_MODE", "YES"]
        app.launch()
        sleep(3)
        
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "01_today"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
    
    func test02_StatsView() {
        let app = XCUIApplication()
        app.launchArguments = ["-DEMO_MODE", "YES"]
        app.launch()
        sleep(2)
        
        let statsTab = app.tabBars.buttons["Stats"]
        XCTAssertTrue(statsTab.waitForExistence(timeout: 5))
        statsTab.tap()
        sleep(2)
        
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "02_stats"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
    
    func test03_SettingsView() {
        let app = XCUIApplication()
        app.launchArguments = ["-DEMO_MODE", "YES"]
        app.launch()
        sleep(2)
        
        let settingsTab = app.tabBars.buttons["Settings"]
        XCTAssertTrue(settingsTab.waitForExistence(timeout: 5))
        settingsTab.tap()
        sleep(2)
        
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "03_settings"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
    
    func test04_AddHabit() {
        let app = XCUIApplication()
        app.launchArguments = ["-DEMO_MODE", "YES"]
        app.launch()
        sleep(2)
        
        // Tap + button to add habit
        let addButton = app.navigationBars.buttons.element(boundBy: 0)
        if addButton.exists {
            addButton.tap()
            sleep(1)
        }
        
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "04_add_habit"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
