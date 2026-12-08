extension ActiveExerciseValue {
    /// The exercise of a template as it starts in a workout: the template's sets and rest
    /// times, with the values of the matching set from the last time the exercise was done.
    /// Sets the last time didn't have keep the template's values. A row of an exercise tracked
    /// per side takes the values of the same set and side.
    init(template: TemplateExerciseValue, lastSets: [WorkoutSetValue]) {
        let sides = template.sets.map(\.side)
        let lastSides = lastSets.map(\.side)
        let sets = template.sets.enumerated().map { index, set in
            let number = SetNumbering.number(at: index, sides: sides)
            let lastIndex = SetNumbering.index(ofSet: number, side: set.side, sides: lastSides)
            return ActiveSetValue(values: lastIndex.map { set.withValues(of: lastSets[$0]) } ?? set)
        }
        self.init(exerciseID: template.exerciseID, sets: sets)
    }
}
