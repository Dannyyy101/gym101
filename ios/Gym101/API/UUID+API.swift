import Foundation

extension UUID {
    /// The id as the API writes it: lowercase.
    var apiValue: String {
        uuidString.lowercased()
    }
}
