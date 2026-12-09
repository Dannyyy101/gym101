import Foundation

/// The username rules of the API: 3 to 20 characters, lowercase letters, digits and underscores.
enum UsernameRules {
    static let range = 3...20

    static func isValid(_ username: String) -> Bool {
        range.contains(username.count) && username.allSatisfy(isAllowed)
    }

    /// `text` lowercased, without characters that are not allowed, cut to the maximum length.
    /// The result can still be too short.
    static func sanitized(_ text: String) -> String {
        String(text.lowercased().filter(isAllowed).prefix(range.upperBound))
    }

    private static func isAllowed(_ character: Character) -> Bool {
        character == "_" || (character.isASCII && (character.isLowercase || character.isNumber))
    }
}
