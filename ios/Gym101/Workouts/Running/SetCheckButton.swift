import SwiftUI

/// The button at the end of a set row that checks the set off, filled green once it is checked
/// (decision 0067).
struct SetCheckButton: View {
    let isCompleted: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "checkmark")
                .font(AppFont.iconSmall)
                .foregroundStyle(isCompleted ? Color.white : AppColor.textMuted)
                .frame(width: SetTableLayout.numberWidth, height: SetTableLayout.numberWidth)
                .background(isCompleted ? AppColor.completed : AppColor.line, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isCompleted ? "Uncheck Set" : "Check Off Set")
    }
}
