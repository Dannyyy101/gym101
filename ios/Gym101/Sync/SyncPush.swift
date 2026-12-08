import Foundation
import SwiftData

extension SyncWorker {
    static let pushBatchSize = 200

    /// Sends the pending changes of all record types, in batches.
    func pushPendingChanges() async throws {
        let changes = try pendingChanges()
        for start in stride(from: 0, to: changes.count, by: Self.pushBatchSize) {
            try await push(Array(changes[start..<min(start + Self.pushBatchSize, changes.count)]))
        }
    }

    private func pendingChanges() throws -> [SentChange] {
        let context = ModelContext(modelContainer)
        return try SyncRegistry.recordTypes.flatMap { try pendingChanges(of: $0, in: context) }
    }

    private func pendingChanges<Record: SyncedRecord>(of type: Record.Type, in context: ModelContext) throws -> [SentChange] {
        try Record.pendingRecords(in: context).map(SentChange.init(record:))
    }

    private func push(_ batch: [SentChange]) async throws {
        let body = Components.Schemas.PushRequest(changes: batch.map(\.change))
        let results = try await client.pushChanges(body: .json(body)).ok.body.json.results
        try apply(results, to: batch)
    }

    /// Applies the results in a fresh context, so edits saved during the push are seen.
    private func apply(_ results: [Components.Schemas.PushResult], to batch: [SentChange]) throws {
        let context = ModelContext(modelContainer)
        for (sent, result) in zip(batch, results) {
            guard let type = SyncRegistry.recordType(for: sent.entityType) else { continue }
            try apply(result, to: sent, as: type, in: context)
        }
        try context.save()
    }

    private func apply<Record: SyncedRecord>(
        _ result: Components.Schemas.PushResult, to sent: SentChange, as type: Record.Type, in context: ModelContext
    ) throws {
        guard let record = try Record.record(id: sent.id, in: context) else { return }
        switch result.result.value1 {
        case .applied:
            applyApplied(result, to: record, sent: sent, in: context)
        case .deleted:
            context.delete(record)
        case .forbidden:
            applyForbidden(result, to: record, sent: sent)
        case .invalid, .unknownType, nil:
            break
        }
    }

    /// The server's record replaces the refused change (e.g. deleting an exercise someone else
    /// created brings it back), unless the record was edited while the push ran.
    private func applyForbidden<Record: SyncedRecord>(
        _ result: Components.Schemas.PushResult, to record: Record, sent: SentChange
    ) {
        guard record.localRevision == sent.localRevision else { return }
        record.applyServerRecord(of: result)
        record.pendingChange = nil
    }

    /// The pending mark is only cleared if the record wasn't edited while the push ran.
    private func applyApplied<Record: SyncedRecord>(
        _ result: Components.Schemas.PushResult, to record: Record, sent: SentChange, in context: ModelContext
    ) {
        if sent.isDelete {
            context.delete(record)
            return
        }
        record.applyServerFields(of: result)
        if record.localRevision == sent.localRevision {
            record.pendingChange = nil
        }
    }
}
