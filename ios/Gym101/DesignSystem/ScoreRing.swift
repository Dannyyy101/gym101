import SwiftUI

/// A progress ring on its track, starting at the top and filling clockwise. Content such as the
/// value goes in the middle.
struct ScoreRing<Content: View>: View {
    /// 0 to 1.
    let progress: Double
    let color: Color
    var lineWidth: CGFloat = 8
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            Circle()
                .stroke(AppColor.line, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            content()
        }
        .padding(lineWidth / 2)
    }
}

#Preview {
    ScoreRing(progress: 0.72, color: AppColor.accent) {
        Text("72%")
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(AppColor.text)
    }
    .frame(width: 96, height: 96)
    .padding()
    .background(AppColor.background)
}
