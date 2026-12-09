import SwiftUI

/// The signed-in user's account, opened from the profile picture: friends and signing out.
struct AccountSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    NavigationLink(value: FriendListRoute()) {
                        FriendsLinkCard()
                    }
                    .buttonStyle(.plain)
                    SignOutButton()
                }
                .padding(.vertical, 8)
            }
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .pageBackground()
            .navigationTitle("Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .friendDestinations()
        }
        .tint(AppColor.text)
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    AccountSheet()
        .previewEnvironment()
}
