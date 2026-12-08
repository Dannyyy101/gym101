import Foundation

/// An exercise in the template form with its sets. The id only identifies the row while editing,
/// because the same exercise may appear more than once.
struct TemplateExerciseDraft: Identifiable {
    let id = UUID()
    var exerciseID: UUID
    var sets: [TemplateSetDraft]

    init(exerciseID: UUID, sets: [TemplateSetValue]) {
        self.exerciseID = exerciseID
        self.sets = sets.map { TemplateSetDraft(value: $0) }
    }

    /// A newly added exercise starts with one empty set.
    init(exerciseID: UUID) {
        self.init(exerciseID: exerciseID, sets: [TemplateSetValue()])
    }

    /// Adds a set with the values of the last one, so equal sets are entered only once.
    mutating func addSet() {
        sets.append(TemplateSetDraft(value: sets.last?.value ?? TemplateSetValue()))
    }

    var value: TemplateExerciseValue {
        TemplateExerciseValue(exerciseID: exerciseID, sets: sets.map(\.value))
    }
}
