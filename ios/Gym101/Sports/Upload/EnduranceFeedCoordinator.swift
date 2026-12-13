import OSLog
import SwiftData

/// Starts uploads of runs, rides and swims to the Feed and makes sure only one runs at a time.
/// An upload requested while one is running starts right after it. Uploads only run while
/// someone is signed in (decision 0082).
@MainActor
final class EnduranceFeedCoordinator {
    private let uploader: EnduranceFeedUploader
    private let authSession: AuthSession
    private var runningUpload: Task<Bool, Never>?
    private var isUploadRequested = false
    private let logger = Logger(subsystem: "com.gym101.Gym101", category: "EnduranceFeed")

    init(modelContainer: ModelContainer, authSession: AuthSession, store: HealthStore) {
        self.authSession = authSession
        let client = APIClientFactory.makeClient(tokenProvider: authSession.tokenProvider)
        uploader = EnduranceFeedUploader(modelContainer: modelContainer, store: store, client: client)
    }

    /// Uploads and returns whether the last upload succeeded, also if one is already running.
    /// Without a signed-in user nothing is uploaded and it returns `true`: there is nothing to
    /// retry until someone signs in.
    @discardableResult
    func upload() async -> Bool {
        guard authSession.canSync else { return true }
        isUploadRequested = true
        let running = runningUpload ?? Task { await runRequestedUploads() }
        runningUpload = running
        return await running.value
    }

    /// Uploads until no further upload was requested meanwhile.
    private func runRequestedUploads() async -> Bool {
        var succeeded = true
        while isUploadRequested {
            isUploadRequested = false
            succeeded = await runUpload()
        }
        runningUpload = nil
        return succeeded
    }

    private func runUpload() async -> Bool {
        do {
            try await uploader.upload()
            return true
        } catch {
            if AuthFailure.requiresSignIn(error) {
                authSession.markSignInRequired()
            }
            logger.error("Posting workouts to the Feed failed: \(error.localizedDescription)")
            return false
        }
    }
}
