import Foundation

/// An exercise of the running workout with its sets, in order.
struct ActiveExerciseValue: Codable, Hashable {
    var exerciseID: UUID
    var sets: [ActiveSetValue]
    /// `true` if the exercise was added during the workout (decision 0084). Optional, because
    /// workouts stored by older app versions don't have it.
    var isAdded: Bool?

    /// The id of the first set the exercise had, once that set was deleted (decision 0088).
    /// Optional for the same reason as `isAdded`.
    var deletedFirstSetID: UUID?

    /// Identifies the exercise while the workout runs, also if it appears more than once: the id
    /// of the first set it had. It stays the same when sets are deleted.
    var id: UUID? {
        deletedFirstSetID ?? sets.first?.id
    }
}
