/// One page of the feed.
struct FeedPostPage {
    let posts: [Components.Schemas.FeedPost]
    /// `nil` on the last page.
    let nextCursor: String?
}
