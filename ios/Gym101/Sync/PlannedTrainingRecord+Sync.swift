import Foundation
import SwiftData

extension PlannedTrainingRecord: SyncedRecord {
    static let entityType = Components.Schemas.EntityType.plannedTraining.rawValue

    func pushChange() -> Components.Schemas.PushChange {
        let isDelete = pendingChange == .delete
        return Components.Schemas.PushChange(
            entityType: .init(value2: Self.entityType),
            id: id.apiValue,
            operation: isDelete ? .delete : .upsert,
            plannedTraining: isDelete ? nil : PlannedTrainingMapping.fields(of: self)
        )
    }

    func applyServerFields(of result: Components.Schemas.PushResult) {
        guard let training = result.plannedTraining else { return }
        PlannedTrainingMapping.applyServerFields(training, to: self)
    }

    func applyServerRecord(of result: Components.Schemas.PushResult) {
        guard let training = result.plannedTraining else { return }
        PlannedTrainingMapping.apply(training, to: self)
    }

    /// Records with a pending change are left alone: the local change wins and is pushed.
    static func apply(_ item: Components.Schemas.FeedItem, in context: ModelContext) throws {
        guard let id = UUID(uuidString: item.id) else { return }
        let existing = try record(id: id, in: context)
        guard existing?.pendingChange == nil else { return }
        if item.deleted {
            existing.map(context.delete)
        } else if let training = item.plannedTraining {
            store(training, over: existing, in: context)
        }
    }

    static func pendingRecords(in context: ModelContext) throws -> [PlannedTrainingRecord] {
        try context.fetch(
            FetchDescriptor(
                predicate: #Predicate<PlannedTrainingRecord> { $0.pendingChangeValue != nil },
                sortBy: [SortDescriptor(\.storedAt)]
            )
        )
    }

    static func record(id: UUID, in context: ModelContext) throws -> PlannedTrainingRecord? {
        try context.fetch(FetchDescriptor(predicate: #Predicate<PlannedTrainingRecord> { $0.id == id })).first
    }

    private static func store(
        _ training: Components.Schemas.PlannedTraining, over existing: PlannedTrainingRecord?, in context: ModelContext
    ) {
        if let existing {
            PlannedTrainingMapping.apply(training, to: existing)
        } else if let record = PlannedTrainingMapping.makeRecord(from: training) {
            context.insert(record)
        }
    }
}
