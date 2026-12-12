import XCTest

/// Signing in against the real Zitadel and a local backend with an empty database (decision 0071).
final class SignInUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testSigningInWithEmailAndPickingAUsernameShowsTheTabs() throws {
        let account = try TestAccount.fromEnvironment()
        let app = XCUIApplication()
        app.launch()

        PermissionDialogs(app: app).answer()
        SignInScreen(app: app).startEmailSignIn()
        let loginSheet = ZitadelLoginSheet(app: app)
        loginSheet.signIn(as: account)
        SavePasswordDialog(app: app).dismiss()
        loginSheet.skipSecondFactorSetup()
        WelcomeScreen(app: app).pickUsername()

        XCTAssertTrue(app.buttons["Training"].waitForExistence(timeout: 60))
    }
}
