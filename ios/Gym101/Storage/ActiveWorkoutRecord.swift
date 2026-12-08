import Foundation
import SwiftData

/// The workout that is running on this device, at most one. It is not synced: finishing it
/// turns it into a `WorkoutRecord`, which is (decision 0031).
@Model
final class ActiveWorkoutRecord {
    /// Becomes the id of the finished workout.
    @Attribute(.unique) var id: UUID
    var templateID: UUID?
    var name: String
    var startedAt: Date
    var exercises: [ActiveExerciseValue]
    /// When the running rest timer ends, `nil` if none runs.
    var restEndsAt: Date?
    /// The exercise whose set started the rest timer.
    var restExerciseID: UUID?

    init(id: UUID, templateID: UUID?, name: String, startedAt: Date, exercises: [ActiveExerciseValue]) {
        self.id = id
        self.templateID = templateID
        self.name = name
        self.startedAt = startedAt
        self.exercises = exercises
    }
}
