import SwiftUI

/// All friends with a check mark on the invited ones. Tapping a friend invites them or withdraws
/// the invitation.
struct InviteFriendsSheet: View {
    let plannedTrainingID: UUID
    @Environment(AuthSession.self) private var auth
    @Environment(SyncCoordinator.self) private var sync
    @Environment(\.dismiss) private var dismiss
    @State private var friends: [Components.Schemas.UserSummary]?
    @State private var invitedIDs: Set<String> = []
    @State private var hasFailed = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(friends ?? [], id: \.id) { friend in
                        row(friend)
                    }
                }
                .padding(20)
            }
            .overlay { placeholder }
            .pageBackground()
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
            .task { await load() }
        }
    }

    @ViewBuilder
    private var placeholder: some View {
        if friends == nil {
            ProgressView()
        } else if friends?.isEmpty == true {
            ContentUnavailableView(
                "No Friends", systemImage: "person.2", description: Text("Add friends from your profile first.")
            )
        }
    }

    private func row(_ friend: Components.Schemas.UserSummary) -> some View {
        Button {
            toggle(friend.id)
        } label: {
            HStack(spacing: 12) {
                UserPicture(username: friend.username, pictureURL: friend.pictureUrl)
                UsernameText(username: friend.username)
                Spacer()
                if invitedIDs.contains(friend.id) {
                    Image(systemName: "checkmark")
                        .font(AppFont.icon)
                        .foregroundStyle(AppColor.accent)
                }
            }
            .card()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(invitedIDs.contains(friend.id) ? .isSelected : [])
    }

    private var client: Client {
        APIClientFactory.makeClient(tokenProvider: auth.tokenProvider)
    }

    private func load() async {
        await sync.sync()
        do {
            let invitees = try await TrainingInvitationService(client: client).invitees(of: plannedTrainingID)
            invitedIDs = Set(invitees.map(\.userID))
            friends = try await FriendsService(client: client).friends()
        } catch {
            friends = []
            hasFailed = true
        }
    }

    private func toggle(_ userID: String) {
        let service = TrainingInvitationService(client: client)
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
