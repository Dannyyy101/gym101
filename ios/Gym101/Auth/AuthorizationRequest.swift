import Foundation

/// One sign-in attempt: the URL that opens the sign-in, and what is needed to check its result.
struct AuthorizationRequest {
    let url: URL
    let state: String
    let pkce: PKCE

    static func make(endpoint: URL, configuration: AuthConfiguration, method: SignInMethod) -> AuthorizationRequest {
        let state = Base64URL.random(byteCount: 16)
        let pkce = PKCE.generate()
        var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "client_id", value: configuration.clientID),
            URLQueryItem(name: "redirect_uri", value: AuthConfiguration.redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: configuration.scopes(for: method).joined(separator: " ")),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "code_challenge", value: pkce.challenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
        ]
        return AuthorizationRequest(url: components.url!, state: state, pkce: pkce)
    }

    /// The authorization code from the redirect, after checking that it belongs to this attempt.
    func code(from callback: URL) throws -> String {
        let items = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems ?? []
        let value = { (name: String) in items.first { $0.name == name }?.value }
        if let error = value("error") {
            throw SignInError.rejected(error)
        }
        guard value("state") == state else {
            throw SignInError.stateMismatch
        }
        guard let code = value("code") else {
            throw SignInError.missingCode
        }
        return code
    }
}

/// Why a sign-in failed after the browser returned.
enum SignInError: Error {
    /// Zitadel or Google answered with an OAuth error, e.g. `access_denied`.
    case rejected(String)
    /// The answer does not belong to the sign-in that was started.
    case stateMismatch
    case missingCode
    /// The token response has no usable ID token.
    case missingUser
}
