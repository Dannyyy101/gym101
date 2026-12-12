import XCTest

/// iOS offers to save the password that was typed into the sign-in page.
@MainActor
struct SavePasswordDialog {
    let app: XCUIApplication

    /// Declines the offer, if there is one. The dialog covers the page until then.
    func dismiss() {
        let button = app.buttons["Not Now"]
        if button.waitForExistence(timeout: 60) {
            button.tap()
        }
    }
}
