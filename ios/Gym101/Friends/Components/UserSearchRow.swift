import SwiftUI

/// One found user, with what can be done about them.
struct UserSearchRow: View {
    enum Relation {
        case none
        case requested
        case friend
    }

    let username: String
    let relation: Relation
    let add: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            UsernameText(username: username)
            Spacer(minLength: 8)
            trailing
        }
        .frame(minHeight: 34)
    }

    @ViewBuilder
    private var trailing: some View {
        switch relation {
        case .none:
            Button("Add", action: add)
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .accessibilityLabel("Add \(username)")
        case .requested:
            status("Requested")
        case .friend:
            status("Friends")
        }
    }

    private func status(_ text: String) -> some View {
        Text(text)
            .font(AppFont.subheadline)
            .foregroundStyle(AppColor.textMuted)
    }
}
