extension ActiveExerciseValue {
    /// Adds an unchecked set with the values and rest of the last one.
    mutating func addSet() {
        sets.append(ActiveSetValue(values: sets.last?.values ?? TemplateSetValue()))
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
            reps: values.reps,
            weightKg: values.weightKg,
            durationSeconds: values.durationSeconds,
            distanceMeters: values.distanceMeters
        )
    }
}
