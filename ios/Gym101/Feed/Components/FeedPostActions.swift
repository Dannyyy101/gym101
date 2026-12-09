import SwiftUI

/// The like button, the reactions, and the menu to react to a post.
struct FeedPostActions: View {
    let post: Components.Schemas.FeedPost
    let toggleLike: () -> Void
    let toggleReaction: (String) -> Void
    let removeReaction: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            likeButton
            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    ForEach(post.reactions, id: \.emoji) { reaction in
                        ReactionChip(reaction: reaction, isOwn: reaction.emoji == post.ownReaction) {
                            toggleReaction(reaction.emoji)
                        }
                    }
                }
                .padding(1)
            }
            .scrollIndicators(.hidden)
            .contentMargins(.horizontal, 0, for: .scrollContent)
            reactionMenu
        }
    }

    private var likeButton: some View {
        Button(action: toggleLike) {
            HStack(spacing: 6) {
                Image(systemName: post.liked ? "heart.fill" : "heart")
                    .foregroundStyle(post.liked ? AppColor.destructive : AppColor.text)
                    .contentTransition(.symbolEffect(.replace))
                Text("\(post.likeCount)")
                    .foregroundStyle(AppColor.textMuted)
                    .monospacedDigit()
            }
            .font(.system(size: 17, weight: .semibold))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .light), trigger: post.liked) { _, isLiked in isLiked }
        .accessibilityLabel(post.liked ? "Unlike" : "Like")
        .accessibilityValue(post.likeCount == 1 ? "1 like" : "\(post.likeCount) likes")
    }

    /// The emoji choices in a row, like a tapback in Messages.
    private var reactionMenu: some View {
        Menu {
            Picker("React", selection: ownReaction) {
                ForEach(ReactionChoices.all, id: \.self) { emoji in
                    Text(emoji).tag(Optional(emoji))
                }
            }
            .pickerStyle(.palette)
            if post.ownReaction != nil {
                Button("Remove Reaction", systemImage: "xmark", role: .destructive, action: removeReaction)
            }
        } label: {
            Image(systemName: "face.smiling")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AppColor.text)
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("React")
    }

    /// The signed-in user's reaction. Choosing an emoji reacts with it.
    private var ownReaction: Binding<String?> {
        Binding {
            post.ownReaction
        } set: { emoji in
            if let emoji {
                toggleReaction(emoji)
            }
        }
    }
}
