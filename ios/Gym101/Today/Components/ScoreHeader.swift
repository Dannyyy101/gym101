import SwiftUI

/// The top of a score page: a large ring with the value and a caption below it.
struct ScoreHeader: View {
    let value: String
    /// Small text under the value inside the ring, e.g. "of 21".
    let unit: String
    let progress: Double
    let color: Color
    let caption: String

    var body: some View {
        VStack(spacing: 16) {
            ScoreRing(progress: progress, color: color, lineWidth: 14) {
                VStack(spacing: 2) {
                    Text(value)
                        .font(.system(size: 40, weight: .bold).monospacedDigit())
                        .foregroundStyle(AppColor.text)
                    Text(unit)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AppColor.textMuted)
                }
            }
            .frame(width: 180, height: 180)
            Text(caption)
                .font(.system(size: 15))
                .foregroundStyle(AppColor.textMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}
