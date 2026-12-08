import Foundation

/// `application/x-www-form-urlencoded` bodies for the token and revocation endpoints.
enum FormEncoding {
    /// Characters that stay as they are; everything else is percent-encoded.
    private static let unreserved = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

    static func encode(_ parameters: [(String, String)]) -> Data {
        let pairs = parameters.map { name, value in "\(escape(name))=\(escape(value))" }
        return Data(pairs.joined(separator: "&").utf8)
    }

    private static func escape(_ string: String) -> String {
        string.addingPercentEncoding(withAllowedCharacters: unreserved) ?? string
    }
}
