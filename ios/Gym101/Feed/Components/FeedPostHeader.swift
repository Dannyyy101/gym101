import SwiftUI

/// The author of a post and when the workout ended.
struct FeedPostHeader: View {
    let username: String
    let endedAt: Date

    var body: some View {
        HStack(spacing: 10) {
            initial
            VStack(alignment: .leading, spacing: 2) {
                UsernameText(username: username)
                Text(endedAt, format: .relative(presentation: .named))
                    .font(.system(size: 13))
                    .foregroundStyle(AppColor.textMuted)
            }
        }
    }

    /// The first letter of the username in a circle, in place of a profile picture.
    private var initial: some View {
        Text(username.prefix(1).uppercased())
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(AppColor.text)
            .frame(width: 36, height: 36)
            .background(AppColor.background, in: Circle())
            .overlay(Circle().stroke(AppColor.line, lineWidth: 1))
            .accessibilityHidden(true)
    }
}
