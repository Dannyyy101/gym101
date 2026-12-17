/// Adds what was added in a workout to the exercises of its template (decision 0084). Nothing the
/// template already has is changed or removed, also not its weights and reps.
enum TemplateAdditions {
    /// The template's exercises with the added sets, followed by the added exercises. An exercise
    /// that appears more than once is matched in order. Equal to `template` if nothing was added.
    static func merge(_ workout: [ActiveExerciseValue], into template: [TemplateExerciseValue]) -> [TemplateExerciseValue] {
        var unmatched = workout
        let extended = template.map { exercise in
            guard let index = unmatched.firstIndex(where: { $0.exerciseID == exercise.exerciseID }) else { return exercise }
            return exercise.adding(addedSets(of: unmatched.remove(at: index), to: exercise))
        }
        return extended + newExercises(from: unmatched)
    }

    /// The exercises the template doesn't have. Without a checked-off set they are left out.
    private static func newExercises(from unmatched: [ActiveExerciseValue]) -> [TemplateExerciseValue] {
        unmatched
            .map { exercise in
                let empty = TemplateExerciseValue(exerciseID: exercise.exerciseID, sets: [])
                return empty.adding(addedSets(of: exercise, to: empty))
            }
            .filter { !$0.sets.isEmpty }
    }

    /// The rows of the sets after the template's last one. Sets that weren't done are left out; a
    /// set tracked per side counts as done if one side is checked off, and keeps all its sides.
    private static func addedSets(of exercise: ActiveExerciseValue, to template: TemplateExerciseValue) -> [TemplateSetValue] {
        let sides = exercise.sides
        let templateSetCount = SetNumbering.setCount(sides: template.sets.map(\.side))
        return exercise.sets.indices
            .filter { SetNumbering.number(at: $0, sides: sides) > templateSetCount }
            .filter { index in
                SetNumbering.indicesOfSet(containing: index, sides: sides).contains { exercise.sets[$0].isCompleted }
            }
            .map { exercise.sets[$0].values }
    }
}

private extension TemplateExerciseValue {
    func adding(_ newSets: [TemplateSetValue]) -> TemplateExerciseValue {
        TemplateExerciseValue(exerciseID: exerciseID, sets: sets + newSets)
    }
}
