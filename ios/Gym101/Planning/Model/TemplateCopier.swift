import Foundation
import SwiftData

/// Copies a friend's template to the user's own templates.
@MainActor
struct TemplateCopier {
    let context: ModelContext

    /// The user's template for `template`: the one they already have, otherwise a new copy.
    @discardableResult
    func copy(_ template: InvitationContent.Template) throws -> WorkoutTemplateRecord {
        let origin = TemplateOrigin(of: template)
        if let existing = origin.template(in: try context.fetch(FetchDescriptor<WorkoutTemplateRecord>())) {
            return existing
        }
        return try insertCopy(of: template, origin: origin)
    }

    private func insertCopy(of template: InvitationContent.Template, origin: TemplateOrigin) throws -> WorkoutTemplateRecord {
        let lookup = ExerciseLookup(try context.fetch(FetchDescriptor<ExerciseRecord>()))
        let record = WorkoutTemplateRecord(
            id: UUID(), name: template.name,
            exercises: StartingValues.apply(to: template.exercises, lookup: lookup), pendingChange: .create
        )
        record.originID = origin.id
        record.localRevision += 1
        context.insert(record)
        try context.save()
        return record
    }
}
