extension Components.Schemas.FeedPost {
    /// The workout id, which is also the post's id.
    var workoutID: String {
        workout.value2.id
    }

    /// The post as it will look once the signed-in user's like is set or removed.
    func withLike(_ isLiked: Bool) -> Self {
        guard isLiked != liked else { return self }
        var post = self
        post.liked = isLiked
        post.likeCount += isLiked ? 1 : -1
        return post
    }

    /// The post as it will look once the signed-in user's reaction is `emoji`, or removed for
    /// `nil`. Reactions keep their order; a new emoji is added at the end.
    func withOwnReaction(_ emoji: String?) -> Self {
        guard emoji != ownReaction else { return self }
        var post = self
        if let old = ownReaction {
            post.reactions = Self.reactions(post.reactions, changing: old, by: -1)
        }
        if let emoji {
            post.reactions = Self.reactions(post.reactions, changing: emoji, by: 1)
        }
        post.ownReaction = emoji
        return post
    }

    /// Adds `delta` to the count of `emoji`, dropping it at zero and adding it if missing.
    private static func reactions(
        _ reactions: [Components.Schemas.ReactionCount],
        changing emoji: String,
        by delta: Int64
    ) -> [Components.Schemas.ReactionCount] {
        var result = reactions
        if let index = result.firstIndex(where: { $0.emoji == emoji }) {
            result[index].count += delta
        } else if delta > 0 {
            result.append(.init(count: delta, emoji: emoji))
        }
        return result.filter { $0.count > 0 }
    }
}
