import SwiftUI

/// Shown until the first sign-in. After that the app never needs a connection again.
struct SignInPage: View {
    @Environment(AuthSession.self) private var auth
    @Environment(SyncCoordinator.self) private var sync
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession
    @State private var isSigningIn = false
    @State private var isShowingFailure = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            intro
            Spacer()
            signInButton
                .padding(.bottom, 24)
        }
        .padding(.horizontal, 20)
        .pageBackground()
        .alert("Couldn't Sign In", isPresented: $isShowingFailure) {
            Button("OK") {}
        } message: {
            Text("Check your connection and try again.")
        }
    }

    private var intro: some View {
        VStack(spacing: 10) {
            Text("Gym101")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(AppColor.text)
            Text("Log every set, even without reception.")
                .font(.system(size: 15))
                .foregroundStyle(AppColor.textMuted)
                .multilineTextAlignment(.center)
        }
    }

    private var signInButton: some View {
        Button {
            Task { await signIn() }
        } label: {
            if isSigningIn {
                ProgressView()
                    .tint(AppColor.onAccent)
            } else {
                Text("Sign in with Google")
            }
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(isSigningIn)
    }

    private func signIn() async {
        isSigningIn = true
        defer { isSigningIn = false }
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

#Preview {
    SignInPage()
        .previewEnvironment()
}
