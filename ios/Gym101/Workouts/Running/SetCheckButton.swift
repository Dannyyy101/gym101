import SwiftUI

/// The button at the end of a set row that checks the set off, filled in the accent color once
/// it is checked.
struct SetCheckButton: View {
    let isCompleted: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "checkmark")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(isCompleted ? AppColor.onAccent : AppColor.textMuted)
                .frame(width: SetTableLayout.numberWidth, height: SetTableLayout.numberWidth)
                .background(isCompleted ? AppColor.accent : AppColor.line, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isCompleted ? "Uncheck Set" : "Check Off Set")
    }
}
