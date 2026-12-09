import Foundation

/// Reads the `preferred_username` claim of a JWT (needs the `profile` scope).
///
/// The signature is not checked, for the same reason as in `JWTSubject`.
enum JWTPreferredUsername {
    static func of(_ jwt: String) -> String? {
        let parts = jwt.split(separator: ".")
        guard parts.count == 3, let payload = Base64URL.decode(String(parts[1])) else {
            return nil
        }
        return (try? JSONDecoder().decode(Claims.self, from: payload))?.preferredUsername
    }

    private struct Claims: Decodable {
        let preferredUsername: String?

        enum CodingKeys: String, CodingKey {
            case preferredUsername = "preferred_username"
        }
    }
}
