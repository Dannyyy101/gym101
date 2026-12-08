import Foundation

/// The values of the template form, before they are saved.
struct WorkoutTemplateDraft {
    var name = ""
    var exercises: [TemplateExerciseDraft] = []

    init() {}

    init(record: WorkoutTemplateRecord) {
        name = record.name
        exercises = record.exercises.map { TemplateExerciseDraft(exerciseID: $0.exerciseID, sets: $0.sets) }
    }

    /// The same rules the server checks, so saved templates are never rejected.
    var isValid: Bool {
        !trimmedName.isEmpty && exercises.allSatisfy { !$0.sets.isEmpty }
    }

    /// Writes the draft into a stored template.
    func apply(to record: WorkoutTemplateRecord) {
        record.name = trimmedName
        record.exercises = exercises.map(\.value)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
