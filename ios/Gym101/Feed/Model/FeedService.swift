/// The feed endpoints of the API (decision 0051). The feed is not synced, so every call needs a
/// connection.
struct FeedService {
    let client: Client

    /// One page of posts, newest first. `cursor` is the `nextCursor` of the previous page, `nil`
    /// for the first one.
    func posts(after cursor: String?) async throws -> FeedPostPage {
        let page = try await client.listFeed(query: .init(cursor: cursor)).ok.body.json
        return FeedPostPage(posts: page.items.map(Self.post), nextCursor: page.nextCursor)
    }

    /// The updated post, `nil` if the workout is no longer in the feed.
    func like(workoutID: String) async throws -> Components.Schemas.FeedPost? {
        switch try await client.likeWorkout(path: .init(workoutId: workoutID)) {
        case let .ok(response): return try response.body.json
        case .notFound: return nil
        default: throw FeedServiceError.unexpectedResponse
        }
    }

    /// The updated post, `nil` if the workout is no longer in the feed.
    func unlike(workoutID: String) async throws -> Components.Schemas.FeedPost? {
        switch try await client.unlikeWorkout(path: .init(workoutId: workoutID)) {
        case let .ok(response): return try response.body.json
        case .notFound: return nil
        default: throw FeedServiceError.unexpectedResponse
        }
    }

    /// Sets the signed-in user's reaction. The updated post, `nil` if the workout is no longer in
    /// the feed.
    func react(workoutID: String, emoji: String) async throws -> Components.Schemas.FeedPost? {
        switch try await client.reactToWorkout(path: .init(workoutId: workoutID), body: .json(.init(emoji: emoji))) {
        case let .ok(response): return try response.body.json
        case .notFound: return nil
        default: throw FeedServiceError.unexpectedResponse
        }
    }

    /// The updated post, `nil` if the workout is no longer in the feed.
    func removeReaction(workoutID: String) async throws -> Components.Schemas.FeedPost? {
        switch try await client.removeReaction(path: .init(workoutId: workoutID)) {
        case let .ok(response): return try response.body.json
        case .notFound: return nil
        default: throw FeedServiceError.unexpectedResponse
        }
    }

    /// The spec repeats the post schema inside the page; both have the same fields.
    private static func post(from item: Components.Schemas.PageFeedPost.ItemsPayloadPayload) -> Components.Schemas.FeedPost {
        Components.Schemas.FeedPost(
            author: item.author,
            likeCount: item.likeCount,
            liked: item.liked,
            ownReaction: item.ownReaction,
            reactions: item.reactions,
            workout: item.workout
        )
    }
}

enum FeedServiceError: Error {
    case unexpectedResponse
}
