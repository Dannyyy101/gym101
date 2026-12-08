import SwiftUI

/// Raised container: surface background, thin border, rounded corners.
struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(AppColor.line, lineWidth: 1))
    }
}

extension View {
    func card() -> some View {
        modifier(CardModifier())
    }
}
