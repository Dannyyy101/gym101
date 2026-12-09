import SwiftUI

/// An incoming request with buttons to accept or decline it.
struct FriendRequestRow: View {
    let username: String
    let accept: () -> Void
    let decline: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            UsernameText(username: username)
            Spacer(minLength: 8)
            Button("Decline", action: decline)
                .buttonStyle(.bordered)
            Button("Accept", action: accept)
                .buttonStyle(.borderedProminent)
                .foregroundStyle(AppColor.onAccent)
        }
        .buttonBorderShape(.capsule)
        .padding(.vertical, 6)
    }
}
