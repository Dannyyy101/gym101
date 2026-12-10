/// The values a copied template starts with. The friend's weights and repetitions are not taken
/// over (decision 0064); sets, rest times, durations and distances are.
enum StartingValues {
    private static let weightKg = 10.0
    private static let reps = 10

    static func apply(to exercises: [TemplateExerciseValue], lookup: ExerciseLookup) -> [TemplateExerciseValue] {
        exercises.map { exercise in
            let columns = SetColumn.values(for: lookup.exercise(exercise.exerciseID)?.trackingTypeValue ?? "")
            var changed = exercise
            changed.sets = exercise.sets.map { apply(to: $0, columns: columns) }
            return changed
        }
    }

    private static func apply(to set: TemplateSetValue, columns: [SetColumn]) -> TemplateSetValue {
        var changed = set
        changed.weightKg = columns.contains(.weight) ? weightKg : nil
        changed.reps = columns.contains(.reps) ? reps : nil
        return changed
    }
}
