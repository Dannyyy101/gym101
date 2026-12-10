import SwiftUI

/// The row of the account sheet that leads to the friends.
struct FriendsLinkCard: View {
    var body: some View {
        HStack(spacing: 12) {
            Text("Friends")
                .font(AppFont.bodyStrong)
                .foregroundStyle(AppColor.text)
            Spacer()
            Image(systemName: "chevron.right")
                .font(AppFont.iconSmall)
                .foregroundStyle(AppColor.textMuted)
        }
        .card()
        .contentShape(Rectangle())
    }
}
