import Foundation
import SwiftData

extension ExerciseRecord: SyncedRecord {
    static let entityType = Components.Schemas.EntityType.exercise.rawValue

    func pushChange() -> Components.Schemas.PushChange {
        let isDelete = pendingChange == .delete
        return Components.Schemas.PushChange(
            entityType: .init(value2: Self.entityType),
            exercise: isDelete ? nil : ExerciseMapping.fields(of: self),
            id: id.apiValue,
            operation: isDelete ? .delete : .upsert
        )
    }

    func applyServerFields(of result: Components.Schemas.PushResult) {
        guard let exercise = result.exercise else { return }
        ExerciseMapping.applyServerFields(exercise, to: self)
    }

    func applyServerRecord(of result: Components.Schemas.PushResult) {
        guard let exercise = result.exercise else { return }
        ExerciseMapping.apply(exercise, to: self)
    }

    /// Records with a pending change are left alone: the local change wins and is pushed.
    static func apply(_ item: Components.Schemas.FeedItem, in context: ModelContext) throws {
        guard let id = UUID(uuidString: item.id) else { return }
        let existing = try record(id: id, in: context)
        guard existing?.pendingChange == nil else { return }
        if item.deleted {
            existing.map(context.delete)
        } else if let exercise = item.exercise {
            store(exercise, over: existing, in: context)
        }
    }

    static func pendingRecords(in context: ModelContext) throws -> [ExerciseRecord] {
        try context.fetch(FetchDescriptor(predicate: #Predicate<ExerciseRecord> { $0.pendingChangeValue != nil }))
    }

    static func record(id: UUID, in context: ModelContext) throws -> ExerciseRecord? {
        try context.fetch(FetchDescriptor(predicate: #Predicate<ExerciseRecord> { $0.id == id })).first
    }

    private static func store(_ exercise: Components.Schemas.Exercise, over existing: ExerciseRecord?, in context: ModelContext) {
        if let existing {
            ExerciseMapping.apply(exercise, to: existing)
        } else if let record = ExerciseMapping.makeRecord(from: exercise) {
            context.insert(record)
        }
    }
}
