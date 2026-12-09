import SwiftUI

/// Round profile picture of another user. Shows the first letter of the username while loading,
/// or if they have no picture.
struct UserPicture: View {
    let username: String
    let pictureURL: String?

    var body: some View {
        AsyncImage(url: pictureURL.flatMap(URL.init(string:))) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            Text(username.prefix(1).uppercased())
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(AppColor.text)
        }
        .frame(width: 36, height: 36)
        .background(AppColor.background)
        .clipShape(Circle())
        .overlay(Circle().stroke(AppColor.line, lineWidth: 1))
        .accessibilityHidden(true)
    }
}
