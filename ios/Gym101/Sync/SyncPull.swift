import Foundation
import SwiftData

extension SyncWorker {
    static let feedName = "all"

    /// Reads the change feed from the stored position until there is nothing more.
    func pullChanges() async throws {
        var cursor = try startPosition()
        var hasMore = true
        while hasMore {
            let page = try await client.syncChanges(query: .init(cursor: cursor)).ok.body.json
            try store(page)
            cursor = page.nextCursor
            hasMore = page.hasMore
        }
    }

    /// The stored position, or the start of the feed if this app version knows entity types it
    /// didn't know at the last pull, so the items skipped before arrive.
    private func startPosition() throws -> String? {
        let context = ModelContext(modelContainer)
        let state = try feedState(in: context)
        if !Set(SyncRegistry.entityTypes).isSubset(of: state.knownEntityTypes) {
            state.cursor = nil
            state.knownEntityTypes = SyncRegistry.entityTypes
            try context.save()
        }
        return state.cursor
    }

    /// Stores the items of one page and the new position in one save.
    private func store(_ page: Components.Schemas.FeedPage) throws {
        let context = ModelContext(modelContainer)
        for item in page.items {
            guard let type = SyncRegistry.recordType(for: EntityTypeName.of(item.entityType)) else { continue }
            try type.apply(item, in: context)
        }
        try feedState(in: context).cursor = page.nextCursor
        try context.save()
    }

    /// The feed's state, created at the start of the feed the first time.
    private func feedState(in context: ModelContext) throws -> SyncState {
        let name = Self.feedName
        let descriptor = FetchDescriptor<SyncState>(predicate: #Predicate { $0.feed == name })
        if let state = try context.fetch(descriptor).first {
            return state
        }
        let state = SyncState(feed: name)
        context.insert(state)
        return state
    }
}
