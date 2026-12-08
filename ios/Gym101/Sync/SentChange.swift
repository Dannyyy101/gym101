import Foundation

/// A pending change as it was sent in a push, with the record's revision at that moment.
struct SentChange {
    let entityType: String
    let id: UUID
    let localRevision: Int
    let change: Components.Schemas.PushChange

    init<Record: SyncedRecord>(record: Record) {
        entityType = Record.entityType
        id = record.id
        localRevision = record.localRevision
        change = record.pushChange()
    }

    var isDelete: Bool {
        change.operation == .delete
    }
}
