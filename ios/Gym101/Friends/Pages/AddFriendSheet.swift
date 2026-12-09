import SwiftUI

/// Search for users by username and send them friend requests.
struct AddFriendSheet: View {
    /// The users who are friends already.
    let friendIDs: Set<String>
    @Environment(AuthSession.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var phase = UserSearchResults.Phase.idle
    @State private var requestedIDs: Set<String> = []
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    searchField
                    UserSearchResults(phase: phase, relation: relation) { userID in
                        Task { await sendRequest(to: userID) }
                    }
                }
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .pageBackground()
            .navigationTitle("Add Friend")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Couldn't Send Request", isPresented: isShowingError) {
                Button("OK") {}
            } message: {
                Text(errorMessage ?? "")
            }
            .onChange(of: query) { _, newValue in query = UsernameRules.sanitized(newValue) }
            .task(id: query) { await search() }
        }
        .tint(AppColor.text)
        .presentationDragIndicator(.visible)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppColor.textMuted)
            FormTextField(placeholder: "Search usernames", text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(AppColor.surface, in: Capsule())
        .overlay(Capsule().stroke(AppColor.line, lineWidth: 1))
    }

    private var isShowingError: Binding<Bool> {
        Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
    }

    private var service: FriendsService {
        FriendsService(client: APIClientFactory.makeClient(tokenProvider: auth.tokenProvider))
    }

    private func relation(to userID: String) -> UserSearchRow.Relation {
        if friendIDs.contains(userID) {
            return .friend
        }
        return requestedIDs.contains(userID) ? .requested : .none
    }

    /// Searches after the user paused typing. A newer query cancels this task.
    private func search() async {
        guard query.count >= FriendsService.minimumQueryLength else {
            phase = .idle
            return
        }
        phase = .loading
        do {
            try await Task.sleep(for: .milliseconds(350))
            phase = .loaded(try await service.users(matching: query))
        } catch is CancellationError {
            return
        } catch {
            phase = .failed
        }
    }

    private func sendRequest(to userID: String) async {
        do {
            switch try await service.sendRequest(to: userID) {
            case .sent:
                requestedIDs.insert(userID)
            case .alreadyConnected:
                errorMessage = "You already have a friend request or friendship with this user."
            case .usernameMissing:
                errorMessage = "Pick a username before adding friends."
            case .userNotFound:
                errorMessage = "This user was not found."
            }
        } catch {
            errorMessage = "Check your connection and try again."
        }
    }
}

#Preview {
    AddFriendSheet(friendIDs: [])
        .previewEnvironment()
}
