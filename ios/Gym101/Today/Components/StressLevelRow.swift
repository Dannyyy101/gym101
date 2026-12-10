import SwiftUI

/// The time spent in one stress level: its name, a bar for the share, the share, and the time.
struct StressLevelRow: View {
    let level: StressLevel
    let duration: TimeInterval
    /// All time with a level together.
    let total: TimeInterval

    private var share: Double {
        total > 0 ? duration / total : 0
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(level.title)
                .font(AppFont.bodyStrong)
                .foregroundStyle(AppColor.text)
                .frame(width: 72, alignment: .leading)
            ProgressBar(progress: share, color: level.color)
            Text("\(Int((share * 100).rounded()))%")
                .font(AppFont.bodyStrong.monospacedDigit())
                .foregroundStyle(AppColor.text)
                .frame(width: 44, alignment: .trailing)
            Text(TimeFormat.clock(duration))
                .font(AppFont.body.monospacedDigit())
                .foregroundStyle(AppColor.textMuted)
                .frame(width: 52, alignment: .trailing)
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}

/// A rounded bar filled from the left on a dim track.
private struct ProgressBar: View {
    /// 0 to 1.
    let progress: Double
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(AppColor.line)
                Capsule().fill(color).frame(width: proxy.size.width * min(max(progress, 0), 1))
            }
        }
        .frame(height: 8)
    }
}
