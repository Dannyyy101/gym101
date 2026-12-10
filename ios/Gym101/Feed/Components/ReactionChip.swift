import SwiftUI

/// An emoji with the number of users who reacted with it. The signed-in user's own reaction is
/// highlighted.
struct ReactionChip: View {
    let reaction: Components.Schemas.ReactionCount
    let isOwn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(reaction.emoji)
                Text("\(reaction.count)")
                    .font(AppFont.subheadlineStrong)
                    .foregroundStyle(isOwn ? AppColor.text : AppColor.textMuted)
                    .monospacedDigit()
            }
            .font(AppFont.body)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(isOwn ? AppColor.line : AppColor.background, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(reaction.emoji), \(reaction.count)")
        .accessibilityAddTraits(isOwn ? .isSelected : [])
    }
}
