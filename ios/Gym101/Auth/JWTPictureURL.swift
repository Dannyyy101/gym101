import Foundation

/// Reads the `picture` claim of a JWT (needs the `profile` scope): the URL of the profile picture.
///
/// The signature is not checked, for the same reason as in `JWTSubject`.
enum JWTPictureURL {
    static func of(_ jwt: String) -> URL? {
        let parts = jwt.split(separator: ".")
        guard parts.count == 3, let payload = Base64URL.decode(String(parts[1])),
              let picture = (try? JSONDecoder().decode(Claims.self, from: payload))?.picture else {
            return nil
        }
        return URL(string: picture)
    }

    private struct Claims: Decodable {
        let picture: String?
    }
}
