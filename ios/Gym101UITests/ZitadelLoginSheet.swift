import XCTest

/// Zitadel's login page in the browser sheet. Fields are found by type and forms are sent with
/// the return key, so the page's language doesn't matter.
@MainActor
struct ZitadelLoginSheet {
    let app: XCUIApplication

    /// Zitadel asks for the login name first and for the password on a second page.
    func signIn(as account: TestAccount) {
        submit(account.email, into: app.webViews.textFields.firstMatch)
        submit(account.password, into: app.webViews.secureTextFields.firstMatch)
    }

    private func submit(_ text: String, into field: XCUIElement) {
        XCTAssertTrue(field.waitForExistence(timeout: 30))
        field.tap()
        field.typeText(text + "\n")
    }
}
