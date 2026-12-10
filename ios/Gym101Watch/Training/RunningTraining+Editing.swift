import Foundation

extension RunningTraining {
    /// Checks the set off or unchecks it. Once every row of a set is checked off, the rest after
    /// the set starts, like on the iPhone (decision 0031).
    mutating func setCompleted(_ isCompleted: Bool, setID: UUID) {
        guard let (exerciseIndex, setIndex) = position(of: setID) else { return }
        exercises[exerciseIndex].sets[setIndex].isCompleted = isCompleted
        if isCompleted {
            startRestIfSetIsDone(exerciseIndex: exerciseIndex, setIndex: setIndex)
        }
    }

    /// Replaces the values of a set.
    mutating func setValues(_ values: TemplateSetValue, setID: UUID) {
        guard let (exerciseIndex, setIndex) = position(of: setID) else { return }
        exercises[exerciseIndex].sets[setIndex].values = values
    }

    mutating func skipRest() {
        restEndsAt = nil
        restExerciseID = nil
    }

    /// The set with this id, `nil` if it doesn't exist (anymore).
    func set(_ id: UUID) -> ActiveSetValue? {
        position(of: id).map { exercises[$0.0].sets[$0.1] }
    }

    private mutating func startRestIfSetIsDone(exerciseIndex: Int, setIndex: Int) {
        let exercise = exercises[exerciseIndex]
        let rows = SetNumbering.indicesOfSet(containing: setIndex, sides: exercise.sides)
        guard rows.allSatisfy({ exercise.sets[$0].isCompleted }), let last = rows.last,
              let seconds = exercise.sets[last].values.restSeconds, seconds > 0 else { return }
        restEndsAt = .now.addingTimeInterval(TimeInterval(seconds))
        restExerciseID = exercise.exerciseID
    }

    private func position(of setID: UUID) -> (Int, Int)? {
        for (exerciseIndex, exercise) in exercises.enumerated() {
            if let setIndex = exercise.sets.firstIndex(where: { $0.id == setID }) {
                return (exerciseIndex, setIndex)
            }
        }
        return nil
    }
}
