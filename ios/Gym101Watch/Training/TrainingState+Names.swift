import Foundation

extension TrainingState {
    /// The exercise as the iPhone sent it, `nil` if it was deleted.
    func exercise(_ id: UUID) -> ExerciseSummary? {
        exercises.first { $0.id == id }
    }

    func name(of exerciseID: UUID) -> String {
        exercise(exerciseID)?.name ?? "Deleted Exercise"
    }
}
