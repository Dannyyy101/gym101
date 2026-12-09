import SwiftUI

/// A row of upright segments, filled from the left up to `progress`, on dim segments.
struct SegmentedBar: View {
    /// 0 to 1.
    let progress: Double
    let color: Color

    private static let segmentCount = 30

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<Self.segmentCount, id: \.self) { index in
                Capsule()
                    .fill(isFilled(index) ? color : AppColor.line)
                    .frame(height: 22)
            }
        }
    }

    private func isFilled(_ index: Int) -> Bool {
        Double(index + 1) <= (min(max(progress, 0), 1) * Double(Self.segmentCount)).rounded()
    }
}

#Preview {
    SegmentedBar(progress: 0.7, color: AppColor.recoveryHigh)
        .padding()
        .background(AppColor.background)
}
