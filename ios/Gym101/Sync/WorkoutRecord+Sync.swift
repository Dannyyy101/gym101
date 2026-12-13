import Foundation
import SwiftData

extension WorkoutRecord: SyncedRecord {
    static let entityType = Components.Schemas.EntityType.workout.rawValue

    func pushChange() -> Components.Schemas.PushChange {
        let isDelete = pendingChange == .delete
        return Components.Schemas.PushChange(
            entityType: .init(value2: Self.entityType),
            id: id.apiValue,
            operation: isDelete ? .delete : .upsert,
            workout: isDelete ? nil : WorkoutMapping.fields(of: self)
        )
    }

    func applyServerFields(of result: Components.Schemas.PushResult) {
        guard let workout = result.workout else { return }
        WorkoutMapping.applyServerFields(workout, to: self)
    }

    func applyServerRecord(of result: Components.Schemas.PushResult) {
        guard let workout = result.workout else { return }
        WorkoutMapping.apply(workout, to: self)
    }

    /// Records with a pending change are left alone: the local change wins and is pushed. Runs,
    /// rides and swims are not stored: the app reads them from Apple Health (decision 0082).
    static func apply(_ item: Components.Schemas.FeedItem, in context: ModelContext) throws {
        guard let id = UUID(uuidString: item.id) else { return }
        let existing = try record(id: id, in: context)
        guard existing?.pendingChange == nil else { return }
        if item.deleted || item.workout?.value1.endurance != nil {
            existing.map(context.delete)
        } else if let workout = item.workout {
            store(workout, over: existing, in: context)
        }
    }

    static func pendingRecords(in context: ModelContext) throws -> [WorkoutRecord] {
        try context.fetch(FetchDescriptor(predicate: #Predicate<WorkoutRecord> { $0.pendingChangeValue != nil }))
    }

    static func record(id: UUID, in context: ModelContext) throws -> WorkoutRecord? {
        try context.fetch(FetchDescriptor(predicate: #Predicate<WorkoutRecord> { $0.id == id })).first
    }

    private static func store(_ workout: Components.Schemas.Workout, over existing: WorkoutRecord?, in context: ModelContext) {
        if let existing {
            WorkoutMapping.apply(workout, to: existing)
        } else if let record = WorkoutMapping.makeRecord(from: workout) {
            context.insert(record)
        }
    }
}
