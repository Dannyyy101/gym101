import XCTest

/// The permissions the app asks for when it is launched for the first time. On a new simulator
/// the dialogs appear late, so they have to be answered before the test goes on; otherwise they
/// pop up in the middle of a later step. A simulator that has answered them shows none.
@MainActor
struct PermissionDialogs {
    let app: XCUIApplication

    /// Notifications first: their alert lies on top of the Apple Health sheet.
    func answer() {
        allowNotifications()
        allowHealthAccess()
    }

    /// The alert belongs to SpringBoard.
    private func allowNotifications() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        tapIfShown(springboard.buttons["Allow"], timeout: 300)
    }

    /// Allows reading all health data, also what was recorded in the past. Apple Health asks on
    /// two pages: first which data, then how far back.
    private func allowHealthAccess() {
        guard app.navigationBars["Health Access"].waitForExistence(timeout: 60) else { return }
        selectAllHealthData()
        scrollAndTapContinue()
        chooseAllRecordedData()
        confirmHealthAccess()
    }

    private func selectAllHealthData() {
        tapIfShown(app.cells["UIA.Health.AuthSheet.AllCategoryButton"], timeout: 60)
    }

    /// "Continue" is below the topics, and the list only creates it once scrolled there. While the
    /// list is still laying out, XCUITest fails the test when asked to tap such a button or
    /// whether it can be tapped, so its position is tapped instead, until the next page shows.
    private func scrollAndTapContinue() {
        for _ in 0..<10 where !allRecordedData.waitForExistence(timeout: 2) {
            app.swipeUp()
            tapIfOnScreen(app.buttons["UIA.Health.Allow.Button"])
        }
    }

    private func tapIfOnScreen(_ element: XCUIElement) {
        guard element.exists, app.windows.firstMatch.frame.contains(element.frame) else { return }
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    }

    private func chooseAllRecordedData() {
        XCTAssertTrue(allRecordedData.waitForExistence(timeout: 60))
        allRecordedData.tap()
    }

    private func confirmHealthAccess() {
        app.buttons["Allow"].tap()
        XCTAssertTrue(allRecordedData.waitForNonExistence(timeout: 60))
    }

    private var allRecordedData: XCUIElement {
        app.staticTexts["All Recorded Data and Future Data"]
    }

    private func tapIfShown(_ button: XCUIElement, timeout: TimeInterval) {
        if button.waitForExistence(timeout: timeout) {
            button.tap()
        }
    }
}
