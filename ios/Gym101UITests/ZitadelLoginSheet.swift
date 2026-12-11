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

    /// Zitadel offers to set up a second factor, unless the user skipped it not long ago.
    func skipSecondFactorSetup() {
        let skip = app.webViews.buttons["Skip"]
        if skip.waitForExistence(timeout: 10) {
            skip.tap()
        }
    }

    private func submit(_ text: String, into field: XCUIElement) {
        focus(field)
        field.typeText(text + "\n")
    }

    /// Characters typed while the keyboard is still sliding in are lost, so this waits for it.
    private func focus(_ field: XCUIElement) {
        XCTAssertTrue(field.waitForExistence(timeout: 60))
        field.tap()
        let returnKey = app.keyboards.buttons["Go"]
        let keyboardIsUp = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isHittable == true"), object: returnKey)
        XCTAssertEqual(XCTWaiter().wait(for: [keyboardIsUp], timeout: 60), .completed)
    }
}
