import Foundation

/// Hands out valid access tokens and refreshes them when needed. Only one refresh runs at a
/// time: Zitadel rotates refresh tokens, so two parallel refreshes would invalidate each other.
actor AccessTokenProvider {
    private let tokenClient: TokenClient
    private let store: TokenStore
    private var tokens: StoredTokens?
    private var runningRefresh: Task<StoredTokens, Error>?

    init(tokenClient: TokenClient, store: TokenStore, tokens: StoredTokens?) {
        self.tokenClient = tokenClient
        self.store = store
        self.tokens = tokens
    }

    func setTokens(_ tokens: StoredTokens?) {
        self.tokens = tokens
    }

    /// A token that is valid for at least another minute.
    func validAccessToken() async throws -> String {
        guard let tokens else {
            throw AuthFailure.signedOut
        }
        if tokens.hasFreshAccessToken {
            return tokens.accessToken
        }
        return try await refreshedTokens().accessToken
    }

    /// A new token after the server rejected `rejectedToken`. If another request already
    /// refreshed in the meantime, that token is returned without refreshing again.
    func accessToken(replacing rejectedToken: String) async throws -> String {
        if let tokens, tokens.accessToken != rejectedToken {
            return tokens.accessToken
        }
        return try await refreshedTokens().accessToken
    }

    private func refreshedTokens() async throws -> StoredTokens {
        if let runningRefresh {
            return try await runningRefresh.value
        }
        let refresh = Task { try await performRefresh() }
        runningRefresh = refresh
        defer { runningRefresh = nil }
        return try await refresh.value
    }

    /// Network errors keep the tokens, so the next sync tries again. A rejected refresh token is
    /// removed, which means the user has to sign in again.
    private func performRefresh() async throws -> StoredTokens {
        guard let current = tokens, let refreshToken = current.refreshToken else {
            throw AuthFailure.signInRequired
        }
        do {
            let refreshed = current.refreshed(with: try await tokenClient.refresh(refreshToken))
            try store.save(refreshed)
            tokens = refreshed
            return refreshed
        } catch TokenError.invalidGrant {
            var rejected = current
            rejected.refreshToken = nil
            try? store.save(rejected)
            tokens = rejected
            throw AuthFailure.signInRequired
        }
    }
}
