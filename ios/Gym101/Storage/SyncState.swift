import SwiftData

/// How far a change feed has been read.
@Model
final class SyncState {
    @Attribute(.unique) var feed: String
    /// The server's opaque read position (`next_cursor`), `nil` to read from the start.
    var cursor: String?
    /// The entity types the app knew when it read the feed from `0`.
    var knownEntityTypes: [String] = []

    init(feed: String) {
        self.feed = feed
    }
}
