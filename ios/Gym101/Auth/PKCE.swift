import CryptoKit
import Foundation

/// Proof Key for Code Exchange (RFC 7636): proves that the app redeeming the authorization code
/// is the one that started the sign-in. Replaces a client secret, which an app can't keep.
struct PKCE {
    let verifier: String
    let challenge: String

    static func generate() -> PKCE {
        let verifier = Base64URL.random(byteCount: 32)
        let challenge = Base64URL.encode(Data(SHA256.hash(data: Data(verifier.utf8))))
        return PKCE(verifier: verifier, challenge: challenge)
    }
}
