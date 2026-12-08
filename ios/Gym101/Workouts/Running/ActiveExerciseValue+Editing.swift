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
