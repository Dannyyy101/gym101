import SwiftUI

/// Invites friends to a planned training. Tapping a friend invites them or withdraws the
/// invitation right away.
struct InviteFriendsSheet: View {
    let plannedTrainingID: UUID
    @Environment(AuthSession.self) private var auth
    @Environment(SyncCoordinator.self) private var sync
    @Environment(\.dismiss) private var dismiss
    @State private var invitedIDs: Set<String> = []
    @State private var hasFailed = false

    var body: some View {
        NavigationStack {
            FriendChecklist(selection: invitedIDs, prepare: loadInvitedIDs, toggle: toggle)
                .navigationTitle("Invite Friends")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
                .alert("Something Went Wrong", isPresented: $hasFailed) {
                    Button("OK") {}
                } message: {
                    Text("Check your connection and try again.")
                }
        }
    }

    private var service: TrainingInvitationService {
        TrainingInvitationService(client: APIClientFactory.makeClient(tokenProvider: auth.tokenProvider))
    }

    /// The training must be on the server before it has invitees, so it is synced first.
    private func loadInvitedIDs() async throws {
        await sync.sync()
        invitedIDs = Set(try await service.invitees(of: plannedTrainingID).map(\.userID))
    }

    private func toggle(_ userID: String) {
        let service = service
        let isInvited = invitedIDs.contains(userID)
        Task {
            do {
                if isInvited {
                    try await service.withdraw(userID: userID, from: plannedTrainingID)
                    invitedIDs.remove(userID)
                } else {
                    try await service.invite(userID: userID, to: plannedTrainingID)
                    invitedIDs.insert(userID)
                }
            } catch {
                hasFailed = true
            }
        }
    }
}
