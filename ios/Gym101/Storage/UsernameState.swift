import Foundation

/// What this device knows about the username of the signed-in user.
enum UsernameState: String {
    /// Not asked the server yet.
    case unknown
    /// The server says the user hasn't picked one: the welcome screen is shown.
    case missing
    case set
}
