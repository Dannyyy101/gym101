import Foundation
import SwiftData

extension SyncWorker {
    /// Asks the API whether the signed-in user has a username, until they have one.
    func fetchUsernameStateIfNotSet() async throws {
        let context = ModelContext(modelContainer)
        guard let account = try context.fetch(FetchDescriptor<LocalAccount>()).first,
              account.usernameState != .set else { return }
        let me = try await client.getMe().ok.body.json
        account.usernameState = me.username == nil ? .missing : .set
        try context.save()
    }
}
