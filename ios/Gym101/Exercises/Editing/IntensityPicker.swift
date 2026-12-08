import SwiftUI

/// Five numbered buttons to pick an intensity from 1 to 5.
struct IntensityPicker: View {
    @Binding var intensity: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { level in
                levelButton(level)
            }
        }
    }

    private func levelButton(_ level: Int) -> some View {
        let isFilled = level <= intensity
        return Button {
            intensity = level
        } label: {
            Text("\(level)")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(isFilled ? AppColor.onAccent : AppColor.textMuted)
                .frame(width: 24, height: 24)
                .background(isFilled ? AppColor.accent : AppColor.line, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Intensity \(level)")
    }
}
