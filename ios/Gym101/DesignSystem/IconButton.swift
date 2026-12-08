import SwiftUI

/// Round button with an SF Symbol, like the profile button of the design.
struct IconButton: View {
    let systemImage: String
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AppColor.text)
                .frame(width: 44, height: 44)
                .background(AppColor.surface, in: Circle())
                .overlay(Circle().stroke(AppColor.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}
