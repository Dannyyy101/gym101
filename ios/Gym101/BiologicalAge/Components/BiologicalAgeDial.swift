import SwiftUI

/// The biological age in an arc of ticks, open at the top. The actual age is at the bottom, younger
/// to the left, older to the right. The ticks from the actual to the biological age are lit.
struct BiologicalAgeDial: View {
    /// `nil` without a result.
    let age: BiologicalAge?

    /// Years from the bottom to each end of the arc.
    private static let range = 10.0
    private static let degreesPerYear = 12.0
    private static let ticksPerYear = 2
    private static let radius: CGFloat = 118
    private static let labelRadius: CGFloat = 144
    /// Edge of the full circle with its labels.
    private static let size = 2 * labelRadius + 20
    /// Height above the open top of the arc, where nothing is drawn.
    private static let emptyTop: CGFloat = 76
    private static let labeledGaps = [-5.0, 0, 5]

    var body: some View {
        ZStack {
            ForEach(Self.tickGaps, id: \.self) { gap in
                tick(at: gap)
            }
            if let age {
                marker(at: age.gap)
                ForEach(Self.labeledGaps, id: \.self) { gap in
                    label(BiologicalAge.text(for: age.actualYears + gap), at: gap)
                }
            }
            center
        }
        .frame(width: Self.size, height: Self.size)
        .frame(height: Self.size - Self.emptyTop, alignment: .bottom)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private static var tickGaps: [Double] {
        let count = Int(range) * ticksPerYear
        return (-count...count).map { Double($0) / Double(ticksPerYear) }
    }

    private func tick(at gap: Double) -> some View {
        Capsule()
            .fill(isLit(gap) ? age?.color ?? AppColor.line : AppColor.line)
            .frame(width: 3, height: gap.truncatingRemainder(dividingBy: 5) == 0 ? 18 : 12)
            .offset(y: Self.radius)
            .rotationEffect(Self.angle(of: gap))
    }

    private func marker(at gap: Double) -> some View {
        Circle()
            .fill(AppColor.surface)
            .strokeBorder(age?.color ?? AppColor.line, lineWidth: 5)
            .frame(width: 20, height: 20)
            .offset(y: Self.radius)
            .rotationEffect(Self.angle(of: gap))
    }

    private func label(_ text: String, at gap: Double) -> some View {
        Text(text)
            .font(AppFont.caption.monospacedDigit())
            .foregroundStyle(AppColor.textMuted)
            .rotationEffect(-Self.angle(of: gap))
            .offset(y: Self.labelRadius)
            .rotationEffect(Self.angle(of: gap))
    }

    private var center: some View {
        VStack(spacing: 4) {
            Text("Biological Age")
                .font(AppFont.subheadlineStrong)
                .foregroundStyle(AppColor.textMuted)
            Text(age.map { BiologicalAge.text(for: $0.years) } ?? "–")
                .font(AppFont.hero.monospacedDigit())
                .foregroundStyle(AppColor.text)
            if let age {
                Text(age.gapText)
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(age.color)
            }
        }
    }

    /// Whether a tick lies between the actual and the biological age.
    private func isLit(_ gap: Double) -> Bool {
        guard let age else { return false }
        return gap >= min(age.gap, 0) && gap <= max(age.gap, 0)
    }

    /// The turn from the bottom of the arc, clockwise (to the left) if younger. Gaps beyond the arc
    /// stop at its end.
    private static func angle(of gap: Double) -> Angle {
        .degrees(-min(max(gap, -range), range) * degreesPerYear)
    }

    private var accessibilityText: String {
        guard let age else { return "Biological age: no data" }
        return "Biological age: \(BiologicalAge.text(for: age.years)), \(age.gapText)"
    }
}

#Preview {
    VStack {
        BiologicalAgeDial(age: BiologicalAge(actualYears: 24.3, gap: -3.4))
        BiologicalAgeDial(age: nil)
    }
    .background(AppColor.background)
}
