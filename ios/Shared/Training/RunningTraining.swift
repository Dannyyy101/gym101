import Foundation

/// The running training as iPhone and Apple Watch exchange it (decision 0061): the same values as
/// the iPhone's `ActiveWorkoutRecord`.
struct RunningTraining: Codable, Hashable {
    /// Becomes the id of the finished workout.
    var id: UUID
    var templateID: UUID?
    var name: String
    var startedAt: Date
    var exercises: [ActiveExerciseValue]
    /// When the running rest timer ends, `nil` if none runs.
    var restEndsAt: Date?
    /// The exercise whose set started the rest timer.
    var restExerciseID: UUID?
}
