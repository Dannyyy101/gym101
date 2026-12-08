import Foundation
import SwiftData

/// Saves template changes made in the app and marks them for the next sync.
@MainActor
enum WorkoutTemplateStore {
    static func create(from draft: WorkoutTemplateDraft, in context: ModelContext) throws {
        let record = WorkoutTemplateRecord(id: UUID(), name: "", exercises: [], pendingChange: .create)
        draft.apply(to: record)
        record.localRevision += 1
        context.insert(record)
        try context.save()
    }

    static func update(_ record: WorkoutTemplateRecord, from draft: WorkoutTemplateDraft, in context: ModelContext) throws {
        draft.apply(to: record)
        if record.pendingChange != .create {
            record.pendingChange = .update
        }
        record.localRevision += 1
        try context.save()
    }

    /// Hides the template right away; the sync deletes it on the server and then on the device.
    static func delete(_ record: WorkoutTemplateRecord, in context: ModelContext) throws {
        record.pendingChange = .delete
        record.localRevision += 1
        try context.save()
    }
}
