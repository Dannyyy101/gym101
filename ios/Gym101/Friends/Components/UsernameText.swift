import SwiftUI

/// Another user's name, as shown in rows.
struct UsernameText: View {
    let username: String

    var body: some View {
        Text("@\(username)")
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(AppColor.text)
            .lineLimit(1)
    }
}
