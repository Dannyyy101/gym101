import Foundation
import SwiftData

/// The account the data on this device belongs to (Zitadel user id). At most one.
@Model
final class LocalAccount {
    @Attribute(.unique) var userID: String
    /// The user's id in the gym101 API (`creator_id` of the exercises they created). `nil` until
    /// a sync has fetched it.
    var serverUserID: UUID?
    /// Whether the user has picked a username (decision 0043).
    var usernameStateRawValue: String = UsernameState.unknown.rawValue
    /// The profile picture URL last sent to the API (decision 0055). `nil` until one was sent.
    var sentPictureURL: String?

    /// Stored as its raw value: SwiftData reads a new enum property of an existing store as `nil`.
    var usernameState: UsernameState {
        get { UsernameState(rawValue: usernameStateRawValue) ?? .unknown }
        set { usernameStateRawValue = newValue.rawValue }
    }

    init(userID: String) {
        self.userID = userID
    }
}
