import Foundation

/// What a friend's invitation says: when to train, and the templates with their exercises.
struct InvitationContent: Codable, Hashable {
    struct Template: Codable, Hashable {
        var id: UUID
        var name: String
        var exercises: [TemplateExerciseValue]
        var originID: UUID?
    }

    var schedule: TrainingSchedule
    var templates: [Template]

    func template(_ id: UUID) -> Template? {
        templates.first { $0.id == id }
    }
}
