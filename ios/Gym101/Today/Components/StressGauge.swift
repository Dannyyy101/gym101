import SwiftUI

/// A gauge of ticks along an arc, open at the bottom. The ticks up to the value are lit in the
/// color of their level, the others are dim. The value and its level go in the middle.
struct StressGauge: View {
    /// 0 to 100, `nil` without data.
    let score: Int?
    let levelTitle: String

    private static let tickCount = 40
    private static let sweep = 270.0
    private static let radius: CGFloat = 52

    var body: some View {
        ZStack {
            ForEach(0..<Self.tickCount, id: \.self) { index in
                Capsule()
                    .fill(color(ofTick: index))
                    .frame(width: 3, height: 10)
                    .offset(y: -Self.radius)
                    .rotationEffect(.degrees(angle(ofTick: index)))
            }
            VStack(spacing: 2) {
                Text(score.map(String.init) ?? "–")
                    .font(.system(size: 32, weight: .bold).monospacedDigit())
                    .foregroundStyle(AppColor.text)
                Text(levelTitle)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(score.map { StressLevel(score: $0).color } ?? AppColor.textMuted)
            }
        }
        .frame(width: 2 * Self.radius + 16, height: 2 * Self.radius + 16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Stress: \(score.map(String.init) ?? "no data")")
    }

    /// From the bottom left, clockwise, to the bottom right.
    private func angle(ofTick index: Int) -> Double {
        -Self.sweep / 2 + Self.sweep * Double(index) / Double(Self.tickCount - 1)
    }

    private func color(ofTick index: Int) -> Color {
        let tickScore = Int((Double(index) / Double(Self.tickCount - 1) * 100).rounded())
        guard let score, tickScore <= score else { return AppColor.line }
        return StressLevel(score: tickScore).color
    }
}

#Preview {
    StressGauge(score: 43, levelTitle: "Medium")
        .padding()
        .background(AppColor.background)
}
