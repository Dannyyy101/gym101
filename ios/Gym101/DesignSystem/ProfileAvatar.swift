import SwiftUI

/// Round profile picture of the signed-in user, from the `picture` claim of the Zitadel ID token.
/// Shows a person symbol while loading, or if there is no picture.
struct ProfileAvatar: View {
    @Environment(AuthSession.self) private var auth
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession
    @State private var isConfirmingSignOut = false

    var body: some View {
        Button { isConfirmingSignOut = true } label: { picture }
            .buttonStyle(.plain)
            .confirmationDialog(
                "Sign out? Data on this device is deleted; synced data stays on the server.",
                isPresented: $isConfirmingSignOut,
                titleVisibility: .visible
            ) {
                Button("Sign Out", role: .destructive) {
                    Task { await auth.signOut { try await webAuthenticationSession.zitadel($0) } }
                }
            }
    }

    private var picture: some View {
        AsyncImage(url: auth.idToken.flatMap(JWTPictureURL.of)) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            Image(systemName: "person.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AppColor.textMuted)
        }
        .frame(width: 36, height: 36)
        .background(AppColor.surface)
        .clipShape(Circle())
        .overlay(Circle().stroke(AppColor.line, lineWidth: 1))
        .accessibilityLabel("Profile")
    }
}

extension View {
    /// Puts the profile picture in the top right of the navigation bar.
    func profileAvatarToolbar() -> some View {
        toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ProfileAvatar()
            }
        }
    }
}
