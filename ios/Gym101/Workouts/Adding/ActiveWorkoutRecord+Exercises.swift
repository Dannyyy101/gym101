import Foundation

extension ActiveWorkoutRecord {
    /// The exercise with this id, `nil` if it was removed.
    func exercise(withID id: UUID?) -> ActiveExerciseValue? {
        exercises.first { $0.id == id }
    }

    /// Writes the changed exercise back. Does nothing if it was removed.
    func update(_ exercise: ActiveExerciseValue) {
        guard let index = exercises.firstIndex(where: { $0.id == exercise.id }) else { return }
        exercises[index] = exercise
    }

    /// Removes the exercise with all its sets, and the rest timer one of them started.
    func remove(_ exercise: ActiveExerciseValue) {
        exercises.removeAll { $0.id == exercise.id }
        if restExerciseID == exercise.exerciseID {
            skipRest()
        }
    }

    /// Deletes the set the row belongs to. An exercise without sets left is removed (decision 0088).
    func deleteSet(containing setID: UUID, of exercise: ActiveExerciseValue) {
        guard var changed = self.exercise(withID: exercise.id) else { return }
        changed.deleteSet(containing: setID)
        if changed.sets.isEmpty {
            remove(exercise)
        } else {
            update(changed)
        }
    }
}
