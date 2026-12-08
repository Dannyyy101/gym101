import Foundation
import SwiftData

/// A SwiftData record type that takes part in the sync (decision 0021). A new data type
/// conforms to this protocol and is listed in `SyncRegistry`; the sync code stays unchanged.
protocol SyncedRecord: PersistentModel {
    /// The `entity_type` of the record in the feed and in pushes.
    static var entityType: String { get }

    var id: UUID { get }
    var pendingChange: PendingChange? { get set }
    /// Grows with every local edit, so a push can tell whether the record changed meanwhile.
    var localRevision: Int { get }

    /// The change that sends the pending change to the server.
    func pushChange() -> Components.Schemas.PushChange

    /// Takes over the fields only the server sets, after the server applied an upsert.
    func applyServerFields(of result: Components.Schemas.PushResult)

    /// Replaces all fields with the server's record, after the server refused the change.
    func applyServerRecord(of result: Components.Schemas.PushResult)

    /// Stores a feed item of this type: inserts, overwrites, or deletes the record.
    static func apply(_ item: Components.Schemas.FeedItem, in context: ModelContext) throws

    /// All records of this type with a pending change.
    static func pendingRecords(in context: ModelContext) throws -> [Self]

    /// The record with `id`, if it is stored.
    static func record(id: UUID, in context: ModelContext) throws -> Self?
}
