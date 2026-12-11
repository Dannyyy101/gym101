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
            signInButtons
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
                .font(AppFont.displayLarge)
                .foregroundStyle(AppColor.text)
            Text("Log every set, even without reception.")
                .font(AppFont.body)
                .foregroundStyle(AppColor.textMuted)
                .multilineTextAlignment(.center)
        }
    }

    private var signInButtons: some View {
        VStack(spacing: 16) {
            googleButton
            #if EMAIL_SIGN_IN
            emailButton
            #endif
        }
    }

    private var googleButton: some View {
        Button {
            Task { await signIn(with: .google) }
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

    #if EMAIL_SIGN_IN
    /// For the test users of the UI tests and for development, not in Release builds (decision 0071).
    private var emailButton: some View {
        Button("Sign In with Email") {
            Task { await signIn(with: .email) }
        }
        .font(AppFont.bodyStrong)
        .disabled(isSigningIn)
    }
    #endif

    private func signIn(with method: SignInMethod) async {
        isSigningIn = true
        defer { isSigningIn = false }
        do {
            try await auth.signIn(with: method) { try await webAuthenticationSession.zitadel($0) }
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
