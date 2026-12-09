import SwiftData
import SwiftUI

/// Shown after the first sign-in until the user has picked a username (decision 0043).
struct WelcomePage: View {
    @Environment(AuthSession.self) private var auth
    @Environment(SyncCoordinator.self) private var sync
    @Query private var accounts: [LocalAccount]
    @State private var username = ""
    @State private var isSaving = false
    @State private var errorMessage: String?
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            intro
            usernameCard
                .padding(.top, 32)
            Spacer()
            continueButton
                .padding(.bottom, 24)
        }
        .padding(.horizontal, 20)
        .pageBackground()
        .onAppear {
            username = UsernameSuggestion.make(fromIDToken: auth.idToken)
            isFocused = true
        }
        .onChange(of: username) { _, newValue in
            username = UsernameRules.sanitized(newValue)
            errorMessage = nil
        }
    }

    private var intro: some View {
        VStack(spacing: 10) {
            Text("Welcome to Gym101")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(AppColor.text)
            Text("Pick a username so your friends can find you. You can't change it later.")
                .font(.system(size: 15))
                .foregroundStyle(AppColor.textMuted)
                .multilineTextAlignment(.center)
        }
    }

    private var usernameCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Username")
            HStack(spacing: 2) {
                Text("@")
                    .font(.system(size: 15))
                    .foregroundStyle(AppColor.textMuted)
                FormTextField(placeholder: "username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($isFocused)
                    .submitLabel(.done)
                    .onSubmit(save)
            }
            Text(errorMessage ?? "3 to 20 characters: letters, digits and underscores.")
                .font(.system(size: 12))
                .foregroundStyle(errorMessage == nil ? AppColor.textMuted : AppColor.destructive)
        }
        .card()
    }

    private var continueButton: some View {
        Button(action: save) {
            if isSaving {
                ProgressView()
                    .tint(AppColor.onAccent)
            } else {
                Text("Continue")
            }
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(isSaving || !UsernameRules.isValid(username))
    }

    private func save() {
        guard !isSaving, UsernameRules.isValid(username) else { return }
        Task { await submit() }
    }

    private func submit() async {
        isSaving = true
        defer { isSaving = false }
        let setter = UsernameSetter(client: APIClientFactory.makeClient(tokenProvider: auth.tokenProvider))
        do {
            switch try await setter.set(username) {
            case .saved:
                accounts.first?.usernameState = .set
            case .alreadySet:
                sync.requestSync()
            case .taken:
                errorMessage = "That username is taken."
            case .invalid:
                errorMessage = "That username isn't allowed."
            }
        } catch {
            errorMessage = "Couldn't save. Check your connection and try again."
        }
    }
}

#Preview {
    WelcomePage()
        .previewEnvironment()
}
