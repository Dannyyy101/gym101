import Foundation

/// Talks to Zitadel's token and revocation endpoints.
struct TokenClient: Sendable {
    let configuration: AuthConfiguration
    let endpoints: OIDCEndpointsProvider

    /// Redeems the authorization code of a sign-in.
    func exchange(code: String, verifier: String) async throws -> TokenResponse {
        try await tokenRequest([
            ("grant_type", "authorization_code"),
            ("code", code),
            ("redirect_uri", AuthConfiguration.redirectURI),
            ("client_id", configuration.clientID),
            ("code_verifier", verifier),
        ])
    }

    /// Gets a new access token. Zitadel also returns a new refresh token; the old one stops working.
    func refresh(_ refreshToken: String) async throws -> TokenResponse {
        try await tokenRequest([
            ("grant_type", "refresh_token"),
            ("refresh_token", refreshToken),
            ("client_id", configuration.clientID),
        ])
    }

    /// Makes the refresh token unusable, when signing out.
    func revoke(_ refreshToken: String) async throws {
        let url = try await endpoints.endpoints().revocationEndpoint
        _ = try await post(url, [
            ("token", refreshToken),
            ("token_type_hint", "refresh_token"),
            ("client_id", configuration.clientID),
        ])
    }

    private func tokenRequest(_ parameters: [(String, String)]) async throws -> TokenResponse {
        let url = try await endpoints.endpoints().tokenEndpoint
        let (data, response) = try await post(url, parameters)
        switch response.statusCode {
        case 200:
            return try JSONDecoder().decode(TokenResponse.self, from: data)
        case 400 where (try? JSONDecoder().decode(OAuthError.self, from: data))?.error == "invalid_grant":
            throw TokenError.invalidGrant
        default:
            throw TokenError.unexpectedStatus(response.statusCode)
        }
    }

    private func post(_ url: URL, _ parameters: [(String, String)]) async throws -> (Data, HTTPURLResponse) {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = FormEncoding.encode(parameters)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let response = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        return (data, response)
    }

    private struct OAuthError: Decodable {
        let error: String
    }
}

enum TokenError: Error {
    /// The code or refresh token is no longer valid (expired, revoked, or already used).
    case invalidGrant
    case unexpectedStatus(Int)
}
