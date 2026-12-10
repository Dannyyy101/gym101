import SwiftUI

/// All friends with a check mark on the selected ones. Needs a connection.
struct FriendChecklist: View {
    private enum Phase {
        case loading
        case failed
        case loaded([Components.Schemas.UserSummary])
    }

    let selection: Set<String>
    /// Loads what the selection depends on, before the friends are shown.
    var prepare: () async throws -> Void = {}
    let toggle: (String) -> Void
    @Environment(AuthSession.self) private var auth
    @State private var phase = Phase.loading

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if case .loaded(let friends) = phase {
                    ForEach(friends, id: \.id) { friend in
                        row(friend)
                    }
                }
            }
            // Without this the scroll view is only as wide as its padding while there are no rows.
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
        }
        .contentMargins(.horizontal, 20, for: .scrollContent)
        .overlay { placeholder }
        .pageBackground()
        .task { await load() }
    }

    @ViewBuilder
    private var placeholder: some View {
        switch phase {
        case .loading:
            ProgressView()
        case .failed:
            ContentUnavailableView(
                "Couldn't Load Friends", systemImage: "wifi.exclamationmark",
                description: Text("Check your connection and try again.")
            )
        case .loaded(let friends) where friends.isEmpty:
            ContentUnavailableView(
                "No Friends", systemImage: "person.2", description: Text("Add friends from your profile first.")
            )
        case .loaded:
            EmptyView()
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
                if selection.contains(friend.id) {
                    Image(systemName: "checkmark")
                        .font(AppFont.icon)
                        .foregroundStyle(AppColor.accent)
                }
            }
            .card()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selection.contains(friend.id) ? .isSelected : [])
    }

    private func load() async {
        let client = APIClientFactory.makeClient(tokenProvider: auth.tokenProvider)
        do {
            try await prepare()
            phase = .loaded(try await FriendsService(client: client).friends())
        } catch {
            phase = .failed
        }
    }
}
