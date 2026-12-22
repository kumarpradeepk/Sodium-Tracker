import XCTest

final class SaltDiscoveryUITests: XCTestCase {
    @MainActor func testCollectJourneyAndPersistence() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-hasOnboarded", "YES", "-notif", "NO", "-notificationPrompt.automaticDisabled", "YES"]
        app.launch()
        app.open(URL(string: "sodiumtracker://event/salt-discovery")!)
        XCTAssertTrue(app.buttons["discovery.label"].waitForExistence(timeout: 15))
        capture(app, "discovery-landing")
        let scenarios: [(String, [String])] = [("label", ["200", "2"]), ("crystal", ["1.5"]), ("compare", ["200", "350"]), ("meal", ["100", "200", "300"]), ("reflection", [])]
        for (step, values) in scenarios {
            let button = app.buttons["discovery.\(step)"]
            if !button.isHittable { app.swipeUp() }
            button.tap()
            for (index, value) in values.enumerated() {
                let field = app.textFields["discovery.input.\(index)"]
                XCTAssertTrue(field.waitForExistence(timeout: 5))
                field.tap()
                if let existing = field.value as? String, !existing.isEmpty, existing != "Enter a value" {
                    field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: existing.count))
                }
                field.typeText(value)
                if app.keyboards.count > 0 { app.toolbars.buttons["Done"].tap() }
            }
            if app.keyboards.count > 0 { app.toolbars.buttons["Done"].tap() }
            if step == "crystal" { capture(app, "discovery-conversion") }
            let collect = app.buttons["discovery.collect"]
            if !collect.isHittable { app.swipeUp() }
            XCTAssertTrue(collect.isEnabled)
            collect.tap()
            XCTAssertTrue(app.buttons["discovery.back"].waitForExistence(timeout: 5))
            app.buttons["discovery.back"].tap()
        }
        app.swipeDown(); app.swipeDown()
        XCTAssertTrue(app.staticTexts["Look what you discovered."].waitForExistence(timeout: 5))
        capture(app, "discovery-complete")
        app.terminate(); app.launch()
        app.open(URL(string: "sodiumtracker://event/salt-discovery")!)
        XCTAssertTrue(app.staticTexts["Look what you discovered."].waitForExistence(timeout: 10))
    }
    @MainActor func testDarkLargeTextLayout() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-hasOnboarded", "YES", "-notif", "NO", "-theme", "dark",
                               "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        app.open(URL(string: "sodiumtracker://event/salt-discovery")!)
        XCTAssertTrue(app.buttons["discovery.label"].waitForExistence(timeout: 15))
        capture(app, "discovery-dark-large-text")
        let label = app.buttons["discovery.label"]
        if !label.isHittable { app.swipeUp() }
        label.tap()
        XCTAssertTrue(app.textFields["discovery.input.0"].waitForExistence(timeout: 5))
        capture(app, "discovery-dark-activity")
    }
    @MainActor private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name; attachment.lifetime = .keepAlways; add(attachment)
    }
}
