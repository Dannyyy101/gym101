import Foundation
import SwiftData

extension WorkoutTemplateRecord: SyncedRecord {
    static let entityType = Components.Schemas.EntityType.workoutTemplate.rawValue

    func pushChange() -> Components.Schemas.PushChange {
        let isDelete = pendingChange == .delete
        return Components.Schemas.PushChange(
            entityType: .init(value2: Self.entityType),
            id: id.apiValue,
            operation: isDelete ? .delete : .upsert,
            workoutTemplate: isDelete ? nil : WorkoutTemplateMapping.fields(of: self)
        )
    }

    func applyServerFields(of result: Components.Schemas.PushResult) {
        guard let template = result.workoutTemplate else { return }
        WorkoutTemplateMapping.applyServerFields(template, to: self)
    }

    func applyServerRecord(of result: Components.Schemas.PushResult) {
        guard let template = result.workoutTemplate else { return }
        WorkoutTemplateMapping.apply(template, to: self)
    }

    /// Records with a pending change are left alone: the local change wins and is pushed.
    static func apply(_ item: Components.Schemas.FeedItem, in context: ModelContext) throws {
        guard let id = UUID(uuidString: item.id) else { return }
        let existing = try record(id: id, in: context)
        guard existing?.pendingChange == nil else { return }
        if item.deleted {
            existing.map(context.delete)
        } else if let template = item.workoutTemplate {
            store(template, over: existing, in: context)
        }
    }

    static func pendingRecords(in context: ModelContext) throws -> [WorkoutTemplateRecord] {
        try context.fetch(FetchDescriptor(predicate: #Predicate<WorkoutTemplateRecord> { $0.pendingChangeValue != nil }))
    }

    static func record(id: UUID, in context: ModelContext) throws -> WorkoutTemplateRecord? {
        try context.fetch(FetchDescriptor(predicate: #Predicate<WorkoutTemplateRecord> { $0.id == id })).first
    }

    private static func store(
        _ template: Components.Schemas.WorkoutTemplate, over existing: WorkoutTemplateRecord?, in context: ModelContext
    ) {
        if let existing {
            WorkoutTemplateMapping.apply(template, to: existing)
        } else if let record = WorkoutTemplateMapping.makeRecord(from: template) {
            context.insert(record)
        }
    }
}
