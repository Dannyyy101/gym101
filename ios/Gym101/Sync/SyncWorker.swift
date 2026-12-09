import Foundation
import SwiftData

/// Runs syncs with the server in the background.
actor SyncWorker: ModelActor {
    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    let client: Client

    init(modelContainer: ModelContainer, client: Client) {
        self.modelContainer = modelContainer
        self.modelExecutor = DefaultSerialModelExecutor(modelContext: ModelContext(modelContainer))
        self.client = client
    }

    /// Sends local changes first, then fetches what changed on the server. `pictureURL` is the
    /// signed-in user's profile picture, sent when it changed.
    func sync(pictureURL: URL?) async throws {
        try await fetchServerUserIDIfMissing()
        try await fetchUsernameStateIfNotSet()
        try await sendPictureIfChanged(pictureURL)
        try await pushPendingChanges()
        try await pullChanges()
        try await pullCategories()
    }
}
