import Foundation
import SwiftData

/// Replaces the stored invitations with the ones on the server.
@MainActor
struct InvitationRefresher {
    let service: TrainingInvitationService
    let context: ModelContext

    /// A failed load (e.g. no connection) keeps the stored invitations.
    func refresh() async {
        do {
            let received = try await service.received()
            try replaceStored(with: received.compactMap(InvitationMapping.makeRecord))
        } catch {
            return
        }
    }

    private func replaceStored(with records: [TrainingInvitationRecord]) throws {
        try context.delete(model: TrainingInvitationRecord.self)
        records.forEach(context.insert)
        try context.save()
    }
}
