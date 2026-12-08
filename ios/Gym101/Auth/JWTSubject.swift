import Foundation

/// Reads the `sub` claim (the Zitadel user id) of a JWT.
///
/// The signature is not checked. That is fine for an ID token the app received directly from
/// the token endpoint over TLS (OpenID Connect Core 3.1.3.7); the backend checks every access
/// token itself.
enum JWTSubject {
    static func of(_ jwt: String) -> String? {
        let parts = jwt.split(separator: ".")
        guard parts.count == 3, let payload = Base64URL.decode(String(parts[1])) else {
            return nil
        }
        let claims = try? JSONDecoder().decode(Claims.self, from: payload)
        return claims?.sub
    }

    private struct Claims: Decodable {
        let sub: String
    }
}
