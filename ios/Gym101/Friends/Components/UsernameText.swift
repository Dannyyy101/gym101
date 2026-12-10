import SwiftUI

/// Another user's name, as shown in rows.
struct UsernameText: View {
    let username: String

    var body: some View {
        Text("@\(username)")
            .font(AppFont.bodyStrong)
            .foregroundStyle(AppColor.text)
            .lineLimit(1)
    }
}
