import SwiftUI

/// Five dots, the first `intensity` of them filled.
struct IntensityDots: View {
    let intensity: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { level in
                Circle()
                    .fill(level <= intensity ? AppColor.accent : AppColor.line)
                    .frame(width: 8, height: 8)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Intensity \(intensity) of 5")
    }
}
