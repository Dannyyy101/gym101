import XCTest

/// The Zitadel user the UI tests sign in with.
struct TestAccount {
    let email: String
    let password: String

    /// Reads `UI_TEST_EMAIL` and `UI_TEST_PASSWORD`, and fails the test if one is missing.
    static func fromEnvironment() throws -> TestAccount {
        TestAccount(
            email: try value(of: "UI_TEST_EMAIL"),
            password: try value(of: "UI_TEST_PASSWORD")
        )
    }

    private static func value(of name: String) throws -> String {
        let value = ProcessInfo.processInfo.environment[name].flatMap { $0.isEmpty ? nil : $0 }
        return try XCTUnwrap(value, "\(name) is not set; see ios/README.md.")
    }
}
