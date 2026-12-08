import SwiftUI

/// Main action of a screen: full width, accent background.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(AppColor.onAccent)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(AppColor.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(opacity(isPressed: configuration.isPressed))
    }

    private func opacity(isPressed: Bool) -> Double {
        guard isEnabled else { return 0.4 }
        return isPressed ? 0.8 : 1
    }
}
