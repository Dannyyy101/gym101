import AuthenticationServices
import SwiftUI

extension WebAuthenticationSession {
    /// Shows `url` in a browser sheet until Zitadel redirects back to the app. Uses the shared
    /// browser session, so a Google account already signed in on the device can be picked.
    func zitadel(_ url: URL) async throws -> URL {
        try await authenticate(
            using: url,
            callback: .customScheme(AuthConfiguration.callbackScheme),
            preferredBrowserSession: .shared,
            additionalHeaderFields: [:]
        )
    }
}

extension Error {
    /// Whether the user closed the browser sheet. That is not an error to show.
    var isCanceledSignIn: Bool {
        (self as? ASWebAuthenticationSessionError)?.code == .canceledLogin
    }
}
