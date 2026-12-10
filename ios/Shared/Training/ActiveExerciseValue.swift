import Foundation

/// An exercise of the running workout with its sets, in order.
struct ActiveExerciseValue: Codable, Hashable {
    var exerciseID: UUID
    var sets: [ActiveSetValue]
}
