import Foundation

extension ActiveExerciseValue {
    /// The side of every set row, in order.
    var sides: [String?] {
        sets.map(\.values.side)
    }

    /// The number of sets; a set of an exercise tracked per side has a row per side.
    var setCount: Int {
        SetNumbering.setCount(sides: sides)
    }

    /// Adds an unchecked set with the values and rest of the last one. For an exercise tracked
    /// per side, the last row of every side is copied.
    mutating func addSet() {
        let copies = SetNumbering.lastIndexOfEachSide(sides: sides).map { ActiveSetValue(values: sets[$0].values) }
        sets.append(contentsOf: copies.isEmpty ? [ActiveSetValue(values: TemplateSetValue())] : copies)
    }

    /// Writes the changed set row back. Does nothing if it was deleted.
    mutating func update(_ set: ActiveSetValue) {
        guard let index = sets.firstIndex(where: { $0.id == set.id }) else { return }
        sets[index] = set
    }

    /// Deletes the set the row belongs to, with the rows of all its sides. The exercise keeps its id.
    mutating func deleteSet(containing setID: UUID) {
        guard let index = sets.firstIndex(where: { $0.id == setID }) else { return }
        let rows = Set(SetNumbering.indicesOfSet(containing: index, sides: sides))
        deletedFirstSetID = id
        sets = sets.enumerated().filter { !rows.contains($0.offset) }.map(\.element)
    }

    /// The checked-off sets as they are saved.
    var completedSets: [WorkoutSetValue] {
        sets.filter(\.isCompleted).map(\.workoutValue)
    }
}

extension ActiveSetValue {
    /// The set's values as saved in a finished workout.
    var workoutValue: WorkoutSetValue {
        WorkoutSetValue(
            side: values.side,
            reps: values.reps,
            weightKg: values.weightKg,
            durationSeconds: values.durationSeconds,
            distanceMeters: values.distanceMeters
        )
    }
}
