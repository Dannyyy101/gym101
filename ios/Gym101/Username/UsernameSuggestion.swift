import Foundation

/// A username to start the welcome screen with, made from the Zitadel ID token.
enum UsernameSuggestion {
    /// The part of `preferred_username` before an `@`, made to fit the username rules.
    /// Empty if the token has none or nothing is left of it.
    static func make(fromIDToken idToken: String?) -> String {
        guard let idToken, let name = JWTPreferredUsername.of(idToken) else {
            return ""
        }
        let localPart = name.split(separator: "@", maxSplits: 1, omittingEmptySubsequences: false).first ?? ""
        return UsernameRules.sanitized(String(localPart))
    }
}
