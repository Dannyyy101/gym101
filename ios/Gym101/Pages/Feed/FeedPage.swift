import SwiftData
import SwiftUI

/// The finished workouts of the signed-in user and their friends, newest first. Pull down to
/// reload; scrolling to the end loads more.
struct FeedPage: View {
    @Environment(AuthSession.self) private var auth
    /// Without a predicate; `ExerciseLookup` skips deleted ones (decision 0028).
    @Query private var exercises: [ExerciseRecord]
    @State private var model = FeedModel()

    var body: some View {
        TabNavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 20) {
                    if case .needsSignIn = auth.state {
                        SignInAgainRow()
                            .card()
                    }
                    posts
                }
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .overlay { placeholder }
            .refreshable { await model.load(with: service) }
            .pageBackground()
            .navigationTitle("Feed")
            .profileAvatarToolbar()
            .navigationBarTitleDisplayMode(.large)
            .alert("Something Went Wrong", isPresented: $model.hasActionFailed) {
                Button("OK") {}
            } message: {
                Text("Check your connection and try again.")
            }
            .task { await model.load(with: service) }
        }
    }

    private var posts: some View {
        let lookup = ExerciseLookup(exercises)
        return ForEach(model.posts, id: \.workoutID) { post in
            FeedPostCard(
                post: post,
                lookup: lookup,
                toggleLike: { Task { await model.toggleLike(of: post, with: service) } },
                toggleReaction: { emoji in Task { await model.toggleReaction(emoji, on: post, with: service) } },
                removeReaction: { Task { await model.removeReaction(from: post, with: service) } }
            )
            .task { await model.loadMore(after: post, with: service) }
        }
    }

    private var service: FeedService {
        FeedService(client: APIClientFactory.makeClient(tokenProvider: auth.tokenProvider))
    }

    /// Shown in place of the posts while there is nothing to show.
    @ViewBuilder
    private var placeholder: some View {
        switch model.phase {
        case .loading:
            ProgressView()
                .tint(AppColor.textMuted)
        case .failed:
            ContentUnavailableView(
                "Couldn't Load Feed",
                systemImage: "wifi.exclamationmark",
                description: Text("Check your connection and pull down to try again.")
            )
            .allowsHitTesting(false)
        case .loaded where model.posts.isEmpty:
            ContentUnavailableView(
                "No Workouts",
                systemImage: "figure.strengthtraining.traditional",
                description: Text("Finished workouts of you and your friends appear here.")
            )
            .allowsHitTesting(false)
        case .loaded:
            EmptyView()
        }
    }
}

#Preview {
    FeedPage()
        .previewEnvironment()
}
