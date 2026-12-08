import SwiftUI

/// Shown while the session has expired: the app keeps working, but syncing needs a new sign-in.
/// Like the "Sign in to iCloud" row in Settings.
struct SignInAgainRow: View {
    @Environment(AuthSession.self) private var auth
    @Environment(SyncCoordinator.self) private var sync
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession
    @State private var isShowingFailure = false

    var body: some View {
        Button {
            Task { await signIn() }
        } label: {
            VStack(alignment: .leading, spacing: 3) {
                Text("Sign In Again")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColor.accent)
                Text("Your session has expired. Sign in to sync your changes.")
                    .font(.system(size: 13))
                    .foregroundStyle(AppColor.textMuted)
            }
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .alert("Couldn't Sign In", isPresented: $isShowingFailure) {
            Button("OK") {}
        } message: {
            Text("Check your connection and try again.")
        }
    }

    private func signIn() async {
        do {
            try await auth.signIn { try await webAuthenticationSession.zitadel($0) }
            sync.requestSync()
        } catch where error.isCanceledSignIn {
            return
        } catch {
            isShowingFailure = true
        }
    }
}
