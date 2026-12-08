import Foundation

/// An exercise of a workout template with its sets, in order. The exercise may have been
/// deleted since; the template keeps its id.
struct TemplateExerciseValue: Codable, Hashable {
    var exerciseID: UUID
    var sets: [TemplateSetValue]
}
