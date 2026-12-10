import Foundation
import SwiftData

/// Saves changes of planned trainings made in the app and marks them for the next sync.
@MainActor
enum PlannedTrainingStore {
    /// Returns the id of the new planned training.
    @discardableResult
    static func create(
        _ schedule: TrainingSchedule, continuing continuesID: UUID? = nil, in context: ModelContext
    ) throws -> UUID {
        let data = try JSONEncoder().encode(schedule)
        let record = PlannedTrainingRecord(id: UUID(), scheduleData: data, continuesID: continuesID, pendingChange: .create)
        record.localRevision += 1
        context.insert(record)
        try context.save()
        return record.id
    }

    static func update(_ record: PlannedTrainingRecord, to schedule: TrainingSchedule, in context: ModelContext) throws {
        record.scheduleData = try JSONEncoder().encode(schedule)
        if record.pendingChange != .create {
            record.pendingChange = .update
        }
        record.localRevision += 1
        try context.save()
    }

    /// Hides the planned training right away; the sync deletes it on the server and then on the
    /// device.
    static func delete(_ record: PlannedTrainingRecord, in context: ModelContext) throws {
        record.pendingChange = .delete
        record.localRevision += 1
        try context.save()
    }
}
