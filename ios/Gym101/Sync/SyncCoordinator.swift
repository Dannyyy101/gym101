import Observation
import OSLog
import SwiftData

/// Starts syncs and makes sure only one runs at a time. A sync requested while one is
/// running starts right after it. Syncs only run while someone is signed in.
@MainActor
@Observable
final class SyncCoordinator {
    private let worker: SyncWorker
    private let authSession: AuthSession
    private(set) var isSyncing = false
    private var isSyncRequested = false
    private let logger = Logger(subsystem: "com.gym101.Gym101", category: "Sync")

    init(modelContainer: ModelContainer, authSession: AuthSession) {
        self.authSession = authSession
        let client = APIClientFactory.makeClient(tokenProvider: authSession.tokenProvider)
        worker = SyncWorker(modelContainer: modelContainer, client: client)
    }

    /// Syncs and returns when done. A failed sync (e.g. no connection) changes nothing;
    /// everything pending is sent with the next one.
    func sync() async {
        guard authSession.canSync else { return }
        isSyncRequested = true
        guard !isSyncing else { return }
        isSyncing = true
        while isSyncRequested {
            isSyncRequested = false
            await runSync()
        }
        isSyncing = false
    }

    /// Starts a sync without waiting for it.
    func requestSync() {
        Task { await sync() }
    }

    private func runSync() async {
        do {
            try await worker.sync(pictureURL: authSession.idToken.flatMap(JWTPictureURL.of))
        } catch {
            if AuthFailure.requiresSignIn(error) {
                authSession.markSignInRequired()
            }
            logger.error("Sync failed: \(error.localizedDescription)")
        }
    }
}
