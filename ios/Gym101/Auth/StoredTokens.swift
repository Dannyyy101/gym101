import Foundation

/// The tokens of the signed-in user, as kept in the Keychain.
struct StoredTokens: Codable, Sendable {
    /// Zitadel user id (`sub`) of the account.
    let userID: String
    var accessToken: String
    /// `nil` once Zitadel rejected it: the user has to sign in again to sync.
    var refreshToken: String?
    var idToken: String?
    var expiresAt: Date

    init(userID: String, response: TokenResponse) {
        self.userID = userID
        accessToken = response.accessToken
        refreshToken = response.refreshToken
        idToken = response.idToken
        expiresAt = Date().addingTimeInterval(TimeInterval(response.expiresIn))
    }

    /// The tokens after a refresh. Keeps the old refresh and ID token if the response has none.
    func refreshed(with response: TokenResponse) -> StoredTokens {
        var tokens = self
        tokens.accessToken = response.accessToken
        tokens.refreshToken = response.refreshToken ?? refreshToken
        tokens.idToken = response.idToken ?? idToken
        tokens.expiresAt = Date().addingTimeInterval(TimeInterval(response.expiresIn))
        return tokens
    }

    /// Whether the access token is still valid for at least a minute.
    var hasFreshAccessToken: Bool {
        expiresAt.timeIntervalSinceNow > 60
    }
}
