import Foundation

/// Invites friends to a planned training that was just created on this device.
@MainActor
struct InvitationSender {
    let service: TrainingInvitationService
    let sync: SyncCoordinator

    /// The training must be on the server before it has invitees, so it is synced first.
    func invite(_ userIDs: Set<String>, to plannedTrainingID: UUID) async throws {
        await sync.sync()
        for userID in userIDs {
            try await service.invite(userID: userID, to: plannedTrainingID)
        }
    }
}
