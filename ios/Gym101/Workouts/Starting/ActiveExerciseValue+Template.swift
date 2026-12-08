extension ActiveExerciseValue {
    /// The exercise of a template as it starts in a workout: the template's sets and rest
    /// times, with the values of the matching set from the last time the exercise was done.
    /// Sets the last time didn't have keep the template's values.
    init(template: TemplateExerciseValue, lastSets: [WorkoutSetValue]) {
        let sets = template.sets.enumerated().map { index, set in
            let values = lastSets.indices.contains(index) ? set.withValues(of: lastSets[index]) : set
            return ActiveSetValue(values: values)
        }
        self.init(exerciseID: template.exerciseID, sets: sets)
    }
}
