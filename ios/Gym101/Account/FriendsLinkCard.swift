import SwiftUI

/// The row of the account sheet that leads to the friends.
struct FriendsLinkCard: View {
    var body: some View {
        HStack(spacing: 12) {
            Text("Friends")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.text)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.textMuted)
        }
        .card()
        .contentShape(Rectangle())
    }
}
