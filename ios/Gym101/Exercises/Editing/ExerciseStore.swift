import Foundation
import SwiftData

/// Saves exercise changes made in the app and marks them for the next sync.
@MainActor
enum ExerciseStore {
    static func create(from draft: ExerciseDraft, in context: ModelContext) throws {
        guard let categoryID = draft.categoryID else { return }
        let record = ExerciseRecord(
            id: UUID(), name: "", details: nil, categoryID: categoryID, trackingTypeValue: "", equipmentValue: "",
            unilateral: false, bodyParts: [], instructions: nil, pendingChange: .create
        )
        draft.apply(to: record)
        record.localRevision += 1
        context.insert(record)
        try context.save()
    }

    static func update(_ record: ExerciseRecord, from draft: ExerciseDraft, in context: ModelContext) throws {
        draft.apply(to: record)
        if record.pendingChange != .create {
            record.pendingChange = .update
        }
        record.localRevision += 1
        try context.save()
    }

    /// Hides the exercise right away; the sync deletes it on the server and then on the device.
    static func delete(_ record: ExerciseRecord, in context: ModelContext) throws {
        record.pendingChange = .delete
        record.localRevision += 1
        try context.save()
    }
}
