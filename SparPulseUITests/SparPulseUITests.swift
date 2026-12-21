import XCTest
import XCUIAutomation

@MainActor
final class SparPulseUITests: XCTestCase {
    private func launch() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-emptyTestStore", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        XCTAssertTrue(app.buttons["Explore demo"].waitForExistence(timeout: 10))
        return app
    }

    func testDemoReturnsToEmptyStore() {
        let app = launch()
        app.buttons["Explore demo"].tap()
        XCTAssertTrue(app.buttons["All transactions"].waitForExistence(timeout: 8))
        app.buttons["All transactions"].tap()
        XCTAssertTrue(app.navigationBars["Transactions"].waitForExistence(timeout: 5))
        app.buttons["Exit demo"].tap()
        XCTAssertTrue(app.buttons["Manage transactions"].waitForExistence(timeout: 5))
    }

    func testSaveTransactionUpdatesHome() {
        let app = launch()
        app.buttons["Manage transactions"].tap()
        app.buttons["Add your first transaction"].tap()
        let title = app.textFields["transaction.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        title.tap()
        title.typeText("Bookshop")
        let amount = app.textFields["transaction.amount"]
        amount.tap()
        amount.typeText("25")
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons["Bookshop"].waitForExistence(timeout: 5))
        app.tabBars.buttons["Home"].tap()
        XCTAssertTrue(app.staticTexts["Bookshop"].waitForExistence(timeout: 5))
    }
}
