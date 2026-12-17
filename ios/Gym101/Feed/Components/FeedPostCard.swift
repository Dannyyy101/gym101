import SwiftUI

/// A finished workout in the feed: who did it and when, its numbers and exercises, and its likes
/// and reactions.
struct FeedPostCard: View {
    let post: Components.Schemas.FeedPost
    let lookup: ExerciseLookup
    let toggleLike: () -> Void
    let toggleReaction: (String) -> Void
    let removeReaction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FeedPostHeader(author: post.author, endedAt: post.workout.value1.endedAt)
            Text(post.workout.value1.name)
                .font(AppFont.displaySmall)
                .foregroundStyle(AppColor.text)
            if let endurance = post.workout.value1.endurance {
                FeedEnduranceStats(endurance: endurance)
            } else {
                FeedWorkoutStats(totals: FeedWorkoutTotals(post.workout))
            }
            if !post.workout.value1.exercises.isEmpty {
                RowDivider()
                FeedExerciseList(exercises: post.workout.value1.exercises, lookup: lookup)
            }
            RowDivider()
            FeedPostActions(
                post: post,
                toggleLike: toggleLike,
                toggleReaction: toggleReaction,
                removeReaction: removeReaction
            )
        }
        .card()
    }
}
