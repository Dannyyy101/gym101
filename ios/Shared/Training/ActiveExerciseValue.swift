import Foundation

/// An exercise of the running workout with its sets, in order.
struct ActiveExerciseValue: Codable, Hashable {
    var exerciseID: UUID
    var sets: [ActiveSetValue]
    /// `true` if the exercise was added during the workout (decision 0084). Optional, because
    /// workouts stored by older app versions don't have it.
    var isAdded: Bool?

    /// Identifies the exercise while the workout runs, also if it appears more than once. Its
    /// first set is never removed.
    var firstSetID: UUID? {
        sets.first?.id
    }
}
