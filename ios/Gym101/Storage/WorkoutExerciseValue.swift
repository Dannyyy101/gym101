import Foundation

/// An exercise of a finished workout with its completed sets, in order. The exercise may have
/// been deleted since; the workout keeps its id.
struct WorkoutExerciseValue: Codable, Hashable {
    var exerciseID: UUID
    var sets: [WorkoutSetValue]
}
