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
                .font(isSelected ? AppFont.bodyStrong : AppFont.body)
                .foregroundStyle(isSelected ? AppColor.accent : AppColor.text)
            Spacer()
            IntensityPicker(intensity: $intensity)
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(AppFont.captionStrong)
                    .foregroundStyle(AppColor.textMuted)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(BodyPart.displayName(of: bodyPart))")
        }
        .padding(.vertical, 4)
    }
}
