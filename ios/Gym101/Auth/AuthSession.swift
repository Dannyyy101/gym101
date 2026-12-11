import Foundation
import Observation
import OSLog
import SwiftData

/// Who is signed in, and signing in and out (decision 0022).
@MainActor
@Observable
final class AuthSession {
    enum State: Equatable {
        case signedOut
        case signedIn(userID: String)
        /// Zitadel rejected the refresh token. The app keeps working; syncing needs a new sign-in.
        case needsSignIn(userID: String)
    }

    private(set) var state: State
    @ObservationIgnored let tokenProvider: AccessTokenProvider
    @ObservationIgnored private let configuration: AuthConfiguration
    @ObservationIgnored private let endpoints: OIDCEndpointsProvider
    @ObservationIgnored private let tokenClient: TokenClient
    @ObservationIgnored private let store: TokenStore
    @ObservationIgnored private let modelContainer: ModelContainer
    @ObservationIgnored private let logger = Logger(subsystem: "com.gym101.Gym101", category: "Auth")

    init(modelContainer: ModelContainer, configuration: AuthConfiguration = .fromBundle()) {
        let endpoints = OIDCEndpointsProvider(issuer: configuration.issuer)
        let tokenClient = TokenClient(configuration: configuration, endpoints: endpoints)
        let store = TokenStore()
        let tokens = store.load()
        self.configuration = configuration
        self.endpoints = endpoints
        self.tokenClient = tokenClient
        self.store = store
        self.modelContainer = modelContainer
        tokenProvider = AccessTokenProvider(tokenClient: tokenClient, store: store, tokens: tokens)
        state = Self.state(for: tokens)
        if let tokens {
            bindLocalData(to: tokens.userID)
        }
    }

    /// Whether syncs may run.
    var canSync: Bool {
        if case .signedIn = state {
            return true
        }
        return false
    }

    /// Runs the sign-in. `authenticate` shows the URL in a browser session and returns the
    /// redirect URL it ends on.
    func signIn(with method: SignInMethod, using authenticate: (URL) async throws -> URL) async throws {
        let request = AuthorizationRequest.make(
            endpoint: try await endpoints.endpoints().authorizationEndpoint,
            configuration: configuration,
            method: method
        )
        let code = try request.code(from: try await authenticate(request.url))
        let response = try await tokenClient.exchange(code: code, verifier: request.pkce.verifier)
        guard let idToken = response.idToken, let userID = JWTSubject.of(idToken) else {
            throw SignInError.missingUser
        }
        let tokens = StoredTokens(userID: userID, response: response)
        try store.save(tokens)
        bindLocalData(to: userID)
        await tokenProvider.setTokens(tokens)
        state = .signedIn(userID: userID)
    }

    /// Signs out: if online, revokes the refresh token and ends the Zitadel session through
    /// `authenticate`, then deletes the tokens and all local data on this device. The Zitadel
    /// session ends first, while the view that presents the browser sheet is still on screen.
    func signOut(using authenticate: (URL) async throws -> URL) async {
        if let tokens = store.load() {
            await endRemoteSession(tokens, using: authenticate)
        }
        state = .signedOut
        await tokenProvider.setTokens(nil)
        store.delete()
        eraseLocalData()
    }

    private func endRemoteSession(_ tokens: StoredTokens, using authenticate: (URL) async throws -> URL) async {
        if let refreshToken = tokens.refreshToken {
            try? await tokenClient.revoke(refreshToken)
        }
        if let idToken = tokens.idToken {
            await endZitadelSession(idToken: idToken, using: authenticate)
        }
    }

    /// The ID token received at sign-in, `nil` if there is none.
    var idToken: String? {
        store.load()?.idToken
    }

    /// Called when a sync found that the refresh token was rejected.
    func markSignInRequired() {
        if case .signedIn(let userID) = state {
            state = .needsSignIn(userID: userID)
        }
    }

    private static func state(for tokens: StoredTokens?) -> State {
        guard let tokens else {
            return .signedOut
        }
        return tokens.refreshToken == nil ? .needsSignIn(userID: tokens.userID) : .signedIn(userID: tokens.userID)
    }

    private func bindLocalData(to userID: String) {
        do {
            try LocalData.bind(to: userID, in: modelContainer.mainContext)
        } catch {
            logger.error("Binding the local data to the account failed: \(error.localizedDescription)")
        }
    }

    private func eraseLocalData() {
        do {
            try LocalData.erase(in: modelContainer.mainContext)
        } catch {
            logger.error("Erasing the local data failed: \(error.localizedDescription)")
        }
    }

    private func endZitadelSession(idToken: String, using authenticate: (URL) async throws -> URL) async {
        guard let endpoints = try? await endpoints.endpoints() else { return }
        _ = try? await authenticate(endpoints.endSessionURL(idToken: idToken, clientID: configuration.clientID))
    }
}
