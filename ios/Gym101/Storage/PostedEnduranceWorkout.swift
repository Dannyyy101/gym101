import Foundation
import SwiftData

/// A run, ride or swim from Apple Health that this device posted to the Feed (decision 0082).
@Model
final class PostedEnduranceWorkout {
    /// The UUID of the workout in Apple Health, which is also its id on the server.
    @Attribute(.unique) var id: UUID

    init(id: UUID) {
        self.id = id
    }
}
