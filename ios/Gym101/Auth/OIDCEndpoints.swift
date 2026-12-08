import Foundation

/// The endpoints of the identity provider, from its OpenID Connect discovery document.
struct OIDCEndpoints: Decodable, Sendable {
    let authorizationEndpoint: URL
    let tokenEndpoint: URL
    let revocationEndpoint: URL
    let endSessionEndpoint: URL

    enum CodingKeys: String, CodingKey {
        case authorizationEndpoint = "authorization_endpoint"
        case tokenEndpoint = "token_endpoint"
        case revocationEndpoint = "revocation_endpoint"
        case endSessionEndpoint = "end_session_endpoint"
    }
}

/// Loads the discovery document once and keeps the endpoints.
actor OIDCEndpointsProvider {
    private let issuer: URL
    private var cached: OIDCEndpoints?

    init(issuer: URL) {
        self.issuer = issuer
    }

    func endpoints() async throws -> OIDCEndpoints {
        if let cached {
            return cached
        }
        let url = issuer.appending(path: ".well-known/openid-configuration")
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let endpoints = try JSONDecoder().decode(OIDCEndpoints.self, from: data)
        cached = endpoints
        return endpoints
    }
}
