import SwiftUI

/// Small rounded label on a filled capsule.
struct Pill: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(AppFont.captionStrong)
            .foregroundStyle(AppColor.textMuted)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(AppColor.surface, in: Capsule())
    }
}
