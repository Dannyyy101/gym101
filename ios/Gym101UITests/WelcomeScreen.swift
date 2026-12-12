import XCTest

/// The page that asks a new user for a username (decision 0043).
@MainActor
struct WelcomeScreen {
    let app: XCUIApplication

    /// Saves the suggested username, or types one if there is no usable suggestion. The page
    /// appears once the first sync learned from the backend that the user has none.
    func pickUsername() {
        waitUntilShown()
        typeUsernameIfNeeded()
        continueButton.tap()
    }

    private var continueButton: XCUIElement {
        app.buttons["Continue"]
    }

    private func waitUntilShown() {
        XCTAssertTrue(app.staticTexts["Welcome to Gym101"].waitForExistence(timeout: 60))
    }

    private func typeUsernameIfNeeded() {
        if !continueButton.isEnabled {
            app.textFields.firstMatch.typeText("uitest")
        }
    }
}
