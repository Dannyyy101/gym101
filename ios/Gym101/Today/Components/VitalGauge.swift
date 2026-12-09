import SwiftUI

/// A vertical bar for the normal range with a stub above and below it, and a dot where the value
/// lies. Values far outside the range stop at the end of a stub.
struct VitalGauge: View {
    let reading: VitalReading

    private let width: CGFloat = 8
    private let stubHeight: CGFloat = 5
    private let spacing: CGFloat = 4
    private let rangeHeight: CGFloat = 56
    private let dotSize: CGFloat = 12

    var body: some View {
        VStack(spacing: spacing) {
            bar(height: stubHeight, opacity: 0.3)
            bar(height: rangeHeight, opacity: 0.8)
            bar(height: stubHeight, opacity: 0.3)
        }
        .overlay(alignment: .top) { dot }
        .frame(width: dotSize)
    }

    private func bar(height: CGFloat, opacity: Double) -> some View {
        Capsule()
            .fill(reading.status == nil ? AppColor.line : AppColor.recoveryHigh.opacity(opacity))
            .frame(width: width, height: height)
    }

    @ViewBuilder
    private var dot: some View {
        if let status = reading.status, let offset = dotOffset {
            Circle()
                .fill(AppColor.surface)
                .strokeBorder(status.color, lineWidth: 3)
                .frame(width: dotSize, height: dotSize)
                .offset(y: offset - dotSize / 2)
        }
    }

    /// Distance of the value's center from the top of the gauge.
    private var dotOffset: CGFloat? {
        guard let value = reading.value, let range = reading.normalRange else { return nil }
        let length = range.upperBound - range.lowerBound
        let shareFromTop = length > 0 ? (range.upperBound - value) / length : shareWithoutSpread(of: value, in: range)
        let offset = stubHeight + spacing + CGFloat(shareFromTop) * rangeHeight
        let height = 2 * (stubHeight + spacing) + rangeHeight
        return min(max(offset, 0), height)
    }

    /// Where a value lies when all earlier values were the same: middle, top end, or bottom end.
    private func shareWithoutSpread(of value: Double, in range: ClosedRange<Double>) -> Double {
        switch VitalStatus(value: value, normalRange: range) {
        case .high: -1
        case .normal: 0.5
        case .low: 2
        }
    }
}
