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
        denyHealthAccess()
    }

    /// The alert belongs to SpringBoard.
    private func allowNotifications() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        tapIfShown(springboard.buttons["Allow"], timeout: 90)
    }

    /// The tests need no health data.
    private func denyHealthAccess() {
        // the button is below the topics, and the list only creates it once scrolled there
        guard app.navigationBars["Health Access"].waitForExistence(timeout: 15) else { return }
        let button = app.buttons["UIA.Health.DoNotAllow.Button"]
        scroll(to: button)
        button.tap()
        confirmDeniedHealthAccess()
    }

    /// Apple Health may follow up with an alert that says where to change the access.
    private func confirmDeniedHealthAccess() {
        tapIfShown(app.alerts["Health Access"].buttons["OK"], timeout: 5)
    }

    private func scroll(to element: XCUIElement) {
        for _ in 0..<10 where !(element.exists && element.isHittable) {
            app.swipeUp()
        }
    }

    private func tapIfShown(_ button: XCUIElement, timeout: TimeInterval) {
        if button.waitForExistence(timeout: timeout) {
            button.tap()
        }
    }
}
