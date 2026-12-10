import SwiftUI

/// The friends invited to a planned training with their answers, and a button to invite more.
/// Needs a connection.
struct InviteesCard: View {
    let plannedTrainingID: UUID
    @Environment(AuthSession.self) private var auth
    @Environment(SyncCoordinator.self) private var sync
    @State private var invitees: [Invitee] = []
    @State private var isInviting = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Friends")
            ForEach(invitees) { invitee in
                row(invitee)
                RowDivider()
            }
            Button {
                isInviting = true
            } label: {
                Label("Invite Friends", systemImage: "person.badge.plus")
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.accent)
            }
            .buttonStyle(.plain)
        }
        .card()
        .sheet(isPresented: $isInviting, onDismiss: { Task { await load() } }) {
            InviteFriendsSheet(plannedTrainingID: plannedTrainingID)
        }
        .task { await load() }
    }

    private func row(_ invitee: Invitee) -> some View {
        HStack(spacing: 12) {
            UserPicture(username: invitee.username, pictureURL: invitee.pictureURL)
            UsernameText(username: invitee.username)
            Spacer()
            Pill(invitee.status.capitalized)
        }
    }

    /// The training must be on the server before it has invitees, so it is synced first.
    private func load() async {
        await sync.sync()
        let client = APIClientFactory.makeClient(tokenProvider: auth.tokenProvider)
        if let loaded = try? await TrainingInvitationService(client: client).invitees(of: plannedTrainingID) {
            invitees = loaded
        }
    }
}
