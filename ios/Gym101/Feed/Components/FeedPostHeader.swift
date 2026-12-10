import SwiftUI

/// The author of a post and when the workout ended.
struct FeedPostHeader: View {
    let author: Components.Schemas.UserSummary
    let endedAt: Date

    var body: some View {
        HStack(spacing: 10) {
            UserPicture(username: author.username, pictureURL: author.pictureUrl)
            VStack(alignment: .leading, spacing: 2) {
                UsernameText(username: author.username)
                Text(endedAt, format: .relative(presentation: .named))
                    .font(AppFont.subheadline)
                    .foregroundStyle(AppColor.textMuted)
            }
        }
    }
}
