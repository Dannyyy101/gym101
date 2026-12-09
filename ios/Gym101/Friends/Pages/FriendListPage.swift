import SwiftUI

/// Incoming friend requests and friends. Pull down to reload, tap + to add a friend, swipe left
/// to remove one.
struct FriendListPage: View {
    @Environment(AuthSession.self) private var auth
    @State private var model = FriendsModel()
    @State private var isAdding = false

    var body: some View {
        List {
            if case .needsSignIn = auth.state {
                signInAgainSection
            }
            if !model.requests.isEmpty {
                requestSection
            }
            if !model.friends.isEmpty {
                friendSection
            }
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(14)
        .contentMargins(.horizontal, 0, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
        .overlay { placeholder }
        .refreshable { await model.load(with: service) }
        .pageBackground()
        .navigationTitle("Friends")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add Friend", systemImage: "plus") { isAdding = true }
            }
        }
        .sheet(isPresented: $isAdding, onDismiss: reload) {
            AddFriendSheet(friendIDs: Set(model.friends.map(\.id)))
        }
        .alert("Something Went Wrong", isPresented: $model.hasActionFailed) {
            Button("OK") {}
        } message: {
            Text("Check your connection and try again.")
        }
        .task { await model.load(with: service) }
    }

    private var service: FriendsService {
        FriendsService(client: APIClientFactory.makeClient(tokenProvider: auth.tokenProvider))
    }

    /// Shown in place of the list while there is nothing to list.
    @ViewBuilder
    private var placeholder: some View {
        switch model.phase {
        case .loading:
            ProgressView()
                .tint(AppColor.textMuted)
        case .failed:
            ContentUnavailableView(
                "Couldn't Load Friends",
                systemImage: "wifi.exclamationmark",
                description: Text("Check your connection and pull down to try again.")
            )
            .allowsHitTesting(false)
        case .loaded where model.requests.isEmpty && model.friends.isEmpty:
            ContentUnavailableView(
                "No Friends",
                systemImage: "person.2",
                description: Text("Tap + to add one.")
            )
            .allowsHitTesting(false)
        case .loaded:
            EmptyView()
        }
    }

    private var signInAgainSection: some View {
        Section {
            SignInAgainRow()
                .cardListRow(.only)
        }
        .listSectionSeparator(.hidden)
    }

    private var requestSection: some View {
        Section {
            ForEach(Array(model.requests.enumerated()), id: \.element.id) { index, request in
                FriendRequestRow(
                    username: request.sender.username,
                    accept: { Task { await model.accept(request, with: service) } },
                    decline: { Task { await model.decline(request, with: service) } }
                )
                .cardListRow(.of(index: index, count: model.requests.count))
            }
        } header: {
            SectionLabel("Friend Requests")
        }
        .listSectionSeparator(.hidden)
    }

    private var friendSection: some View {
        Section {
            ForEach(Array(model.friends.enumerated()), id: \.element.id) { index, friend in
                UsernameText(username: friend.username)
                    .padding(.vertical, 12)
                    .cardListRow(.of(index: index, count: model.friends.count))
            }
            .onDelete(perform: remove)
        } header: {
            SectionLabel("Friends")
        }
        .listSectionSeparator(.hidden)
    }

    private func remove(at offsets: IndexSet) {
        let removed = offsets.map { model.friends[$0] }
        Task { await model.remove(removed, with: service) }
    }

    private func reload() {
        Task { await model.load(with: service) }
    }
}

#Preview {
    NavigationStack {
        FriendListPage()
    }
    .previewEnvironment()
}
