import SwiftUI

/// One score on the Today page: a ring with the value in the middle and the name below.
struct RingTile: View {
    let title: String
    /// "–" without data.
    let value: String
    let progress: Double
    let color: Color

    var body: some View {
        VStack(spacing: 10) {
            ScoreRing(progress: progress, color: color, lineWidth: 7) {
                Text(value)
                    .font(.system(size: 18, weight: .bold).monospacedDigit())
                    .foregroundStyle(AppColor.text)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .padding(.horizontal, 10)
            }
            .frame(width: 84, height: 84)
            SectionLabel(title)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(value)")
    }
}
