import SwiftUI

/// Signs out after a confirmation.
struct SignOutButton: View {
    @Environment(AuthSession.self) private var auth
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession
    @State private var isConfirming = false

    var body: some View {
        DestructiveRowButton(title: "Sign Out") { isConfirming = true }
            .confirmationDialog(
                "Sign out? Data on this device is deleted; synced data stays on the server.",
                isPresented: $isConfirming,
                titleVisibility: .visible
            ) {
                Button("Sign Out", role: .destructive) {
                    Task { await signOut() }
                }
            }
    }

    private func signOut() async {
        await auth.signOut { try await webAuthenticationSession.zitadel($0) }
    }
}
