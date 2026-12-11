import XCTest

/// The app's sign-in page.
@MainActor
struct SignInScreen {
    let app: XCUIApplication

    /// Taps "Sign In with Email" and allows the system to open the Zitadel page.
    func startEmailSignIn() {
        tapEmailButton()
        confirmSystemDialog()
    }

    private func tapEmailButton() {
        let button = app.buttons["Sign In with Email"]
        XCTAssertTrue(button.waitForExistence(timeout: 30))
        button.tap()
    }

    /// iOS asks before an app opens a sign-in page. The dialog belongs to SpringBoard.
    private func confirmSystemDialog() {
        let button = XCUIApplication(bundleIdentifier: "com.apple.springboard").buttons["Continue"]
        XCTAssertTrue(button.waitForExistence(timeout: 10))
        button.tap()
    }
}
