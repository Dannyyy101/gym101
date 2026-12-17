import Foundation

extension ActiveWorkoutRecord {
    /// The exercise whose first set has this id, `nil` if it was removed.
    func exercise(withFirstSet id: UUID?) -> ActiveExerciseValue? {
        exercises.first { $0.firstSetID == id }
    }

    /// Writes the changed exercise back. Does nothing if it was removed.
    func update(_ exercise: ActiveExerciseValue) {
        guard let index = exercises.firstIndex(where: { $0.firstSetID == exercise.firstSetID }) else { return }
        exercises[index] = exercise
    }

    /// Removes the exercise with all its sets, and the rest timer one of them started.
    func remove(_ exercise: ActiveExerciseValue) {
        exercises.removeAll { $0.firstSetID == exercise.firstSetID }
        if restExerciseID == exercise.exerciseID {
            skipRest()
        }
    }
}
