import SwiftUI

/// A chosen body part in the form: its name, its intensity, and a button to remove it.
struct BodyPartIntensityRow: View {
    let bodyPart: String
    @Binding var intensity: Int
    let isSelected: Bool
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text(BodyPart.displayName(of: bodyPart))
                .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? AppColor.accent : AppColor.text)
            Spacer()
            IntensityPicker(intensity: $intensity)
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppColor.textMuted)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(BodyPart.displayName(of: bodyPart))")
        }
        .padding(.vertical, 4)
    }
}
