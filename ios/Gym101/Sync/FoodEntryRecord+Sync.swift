import Foundation
import SwiftData

extension FoodEntryRecord: SyncedRecord {
    static let entityType = Components.Schemas.EntityType.foodEntry.rawValue

    func pushChange() -> Components.Schemas.PushChange {
        let isDelete = pendingChange == .delete
        return Components.Schemas.PushChange(
            entityType: .init(value2: Self.entityType),
            foodEntry: isDelete ? nil : FoodEntryMapping.fields(of: self),
            id: id.apiValue,
            operation: isDelete ? .delete : .upsert
        )
    }

    func applyServerFields(of result: Components.Schemas.PushResult) {
        guard let entry = result.foodEntry else { return }
        FoodEntryMapping.applyServerFields(entry, to: self)
    }

    func applyServerRecord(of result: Components.Schemas.PushResult) {
        guard let entry = result.foodEntry else { return }
        FoodEntryMapping.apply(entry, to: self)
    }

    /// Records with a pending change are left alone: the local change wins and is pushed.
    static func apply(_ item: Components.Schemas.FeedItem, in context: ModelContext) throws {
        guard let id = UUID(uuidString: item.id) else { return }
        let existing = try record(id: id, in: context)
        guard existing?.pendingChange == nil else { return }
        if item.deleted {
            existing.map(context.delete)
        } else if let entry = item.foodEntry {
            store(entry, over: existing, in: context)
        }
    }

    static func pendingRecords(in context: ModelContext) throws -> [FoodEntryRecord] {
        try context.fetch(FetchDescriptor(predicate: #Predicate<FoodEntryRecord> { $0.pendingChangeValue != nil }))
    }

    static func record(id: UUID, in context: ModelContext) throws -> FoodEntryRecord? {
        try context.fetch(FetchDescriptor(predicate: #Predicate<FoodEntryRecord> { $0.id == id })).first
    }

    private static func store(_ entry: Components.Schemas.FoodEntry, over existing: FoodEntryRecord?, in context: ModelContext) {
        if let existing {
            FoodEntryMapping.apply(entry, to: existing)
        } else if let record = FoodEntryMapping.makeRecord(from: entry) {
            context.insert(record)
        }
    }
}
