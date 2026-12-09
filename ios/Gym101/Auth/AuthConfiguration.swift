import Foundation

/// Sign-in settings, from the `AUTH_*` build settings written to Info.plist (decision 0022).
struct AuthConfiguration: Sendable {
    /// Scheme of the redirect URIs registered for the app in Zitadel.
    static let callbackScheme = "com.gym101.gym101"
    static let redirectURI = "\(callbackScheme):/auth/callback"
    static let postLogoutRedirectURI = "\(callbackScheme):/auth/signed-out"

    /// The Zitadel instance.
    let issuer: URL
    /// Client id of the application "Gym101 iOS" in Zitadel.
    let clientID: String
    /// Id of the gym101 project in Zitadel, the audience the backend checks.
    let projectID: String
    /// Id of the Google identity provider in Zitadel.
    let googleIdentityProviderID: String

    /// `profile` for the name that suggests the username, `offline_access` for refresh tokens, the project as audience of the access token, and the
    /// Google provider, so Zitadel goes straight to Google instead of showing its login page.
    var scopes: [String] {
        [
            "openid",
            "profile",
            "offline_access",
            "urn:zitadel:iam:org:project:id:\(projectID):aud",
            "urn:zitadel:iam:org:idp:id:\(googleIdentityProviderID)",
        ]
    }

    static func fromBundle() -> AuthConfiguration {
        guard let issuer = URL(string: infoValue("AuthIssuer")) else {
            fatalError("The AUTH_ISSUER build setting is not a valid URL.")
        }
        return AuthConfiguration(
            issuer: issuer,
            clientID: infoValue("AuthClientID"),
            projectID: infoValue("AuthProjectID"),
            googleIdentityProviderID: infoValue("AuthGoogleIDPID")
        )
    }

    private static func infoValue(_ key: String) -> String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String, !value.isEmpty else {
            fatalError("The Info.plist value \(key) is missing; check the AUTH_* build settings.")
        }
        return value
    }
}
