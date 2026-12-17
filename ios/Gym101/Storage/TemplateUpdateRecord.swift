import Foundation
import SwiftData

/// A question the user still has to answer: whether the sets and exercises they added in a
/// finished workout should be added to its template (decision 0084). It is stored, so it is also
/// asked after the app was closed or the workout was finished on Apple Watch. Not synced.
@Model
final class TemplateUpdateRecord {
    /// The id of the finished workout.
    @Attribute(.unique) var id: UUID
    var templateID: UUID
    /// The exercises of the workout when it was finished, with all their sets.
    var exercises: [ActiveExerciseValue]

    init(id: UUID, templateID: UUID, exercises: [ActiveExerciseValue]) {
        self.id = id
        self.templateID = templateID
        self.exercises = exercises
    }
}
