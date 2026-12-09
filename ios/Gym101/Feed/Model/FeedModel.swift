import Observation

/// The posts shown on the feed page.
@MainActor
@Observable
final class FeedModel {
    enum Phase {
        case loading
        case failed
        case loaded
    }

    private(set) var phase = Phase.loading
    private(set) var posts: [Components.Schemas.FeedPost] = []
    /// Where the next page starts; `nil` once the last page is loaded.
    private var nextCursor: String?
    private var isLoadingMore = false
    /// Set when liking or reacting failed.
    var hasActionFailed = false

    /// Loads the first page again. A failed reload keeps the posts already shown.
    func load(with service: FeedService) async {
        do {
            let page = try await service.posts(after: nil)
            posts = page.posts
            nextCursor = page.nextCursor
            phase = .loaded
        } catch {
            if phase != .loaded {
                phase = .failed
            }
        }
    }

    /// Loads the next page when `post` is the last one shown. A failure is retried the next time
    /// the last post appears.
    func loadMore(after post: Components.Schemas.FeedPost, with service: FeedService) async {
        guard post.workoutID == posts.last?.workoutID, let cursor = nextCursor, !isLoadingMore else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        guard let page = try? await service.posts(after: cursor) else { return }
        let shownIDs = Set(posts.map(\.workoutID))
        posts += page.posts.filter { !shownIDs.contains($0.workoutID) }
        nextCursor = page.nextCursor
    }

    /// Likes the post, or removes the like if the signed-in user already liked it.
    func toggleLike(of post: Components.Schemas.FeedPost, with service: FeedService) async {
        let isLiked = !post.liked
        await change(post, to: post.withLike(isLiked)) {
            isLiked ? try await service.like(workoutID: post.workoutID) : try await service.unlike(workoutID: post.workoutID)
        }
    }

    /// Reacts with `emoji`, or removes the reaction if it is already the signed-in user's one.
    func toggleReaction(_ emoji: String, on post: Components.Schemas.FeedPost, with service: FeedService) async {
        if post.ownReaction == emoji {
            await removeReaction(from: post, with: service)
        } else {
            await change(post, to: post.withOwnReaction(emoji)) {
                try await service.react(workoutID: post.workoutID, emoji: emoji)
            }
        }
    }

    func removeReaction(from post: Components.Schemas.FeedPost, with service: FeedService) async {
        await change(post, to: post.withOwnReaction(nil)) {
            try await service.removeReaction(workoutID: post.workoutID)
        }
    }

    /// Shows `expected` right away and replaces it with the server's answer. A post the server no
    /// longer has is removed; if the request fails, the post goes back to `original`.
    private func change(
        _ original: Components.Schemas.FeedPost,
        to expected: Components.Schemas.FeedPost,
        request: () async throws -> Components.Schemas.FeedPost?
    ) async {
        replace(expected)
        do {
            if let updated = try await request() {
                replace(updated)
            } else {
                posts.removeAll { $0.workoutID == original.workoutID }
            }
        } catch {
            replace(original)
            hasActionFailed = true
        }
    }

    private func replace(_ post: Components.Schemas.FeedPost) {
        guard let index = posts.firstIndex(where: { $0.workoutID == post.workoutID }) else { return }
        posts[index] = post
    }
}
