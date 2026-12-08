import Foundation
import SwiftData

extension SyncWorker {
    /// Fetches the signed-in user's id in the API once and stores it with the local account.
    func fetchServerUserIDIfMissing() async throws {
        let context = ModelContext(modelContainer)
        guard let account = try context.fetch(FetchDescriptor<LocalAccount>()).first,
              account.serverUserID == nil else { return }
        let me = try await client.getMe().ok.body.json
        account.serverUserID = UUID(uuidString: me.id)
        try context.save()
    }
}
