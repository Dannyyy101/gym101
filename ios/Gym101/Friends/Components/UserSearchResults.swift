import SwiftUI

/// What the user search shows below the field: a hint, a spinner, the users, or a message.
struct UserSearchResults: View {
    enum Phase {
        case idle
        case loading
        case failed
        case loaded([Components.Schemas.UserSummary])
    }

    let phase: Phase
    let relation: (String) -> UserSearchRow.Relation
    let add: (String) -> Void

    var body: some View {
        switch phase {
        case .idle:
            message("Type at least \(FriendsService.minimumQueryLength) characters of a username.")
        case .loading:
            ProgressView()
                .tint(AppColor.textMuted)
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
        case .failed:
            message("The search failed. Check your connection and try again.")
        case .loaded(let users) where users.isEmpty:
            message("No user found.")
        case .loaded(let users):
            list(users)
        }
    }

    private func list(_ users: [Components.Schemas.UserSummary]) -> some View {
        VStack(spacing: 12) {
            ForEach(users, id: \.id) { user in
                if user.id != users.first?.id {
                    RowDivider()
                }
                UserSearchRow(username: user.username, relation: relation(user.id)) {
                    add(user.id)
                }
            }
        }
        .card()
    }

    private func message(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 15))
            .foregroundStyle(AppColor.textMuted)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, 24)
    }
}
