import Foundation
import SwiftData

/// The account the data on this device belongs to (Zitadel user id). At most one.
@Model
final class LocalAccount {
    @Attribute(.unique) var userID: String
    /// The user's id in the gym101 API (`creator_id` of the exercises they created). `nil` until
    /// a sync has fetched it.
    var serverUserID: UUID?

    init(userID: String) {
        self.userID = userID
    }
}
