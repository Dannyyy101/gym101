import SwiftUI

/// A set of the running training: its number and values, which open the editor, and the button
/// that checks it off.
struct TrainingSetRow: View {
    let number: String
    let summary: String
    let isCompleted: Bool
    let onEdit: () -> Void
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onEdit) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Set \(number)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(summary)
                        .font(.body)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button(action: onToggle) {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isCompleted ? Color.green : Color.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isCompleted ? "Uncheck Set" : "Check Off Set")
        }
    }
}
