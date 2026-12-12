import SwiftUI

/// "Progress" at the bottom of an exercise card: opens the exercise's progress chart.
struct ProgressButton: View {
    let exerciseID: UUID
    let name: String
    /// `nil` if the exercise was deleted.
    let exercise: ExerciseRecord?
    @State private var isShowingProgress = false

    var body: some View {
        Button {
            isShowingProgress = true
        } label: {
            Label("Progress", systemImage: "chart.xyaxis.line")
                .font(AppFont.bodyStrong)
                .foregroundStyle(AppColor.accent)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Progress of \(name)")
        .sheet(isPresented: $isShowingProgress) {
            ExerciseProgressSheet(
                exerciseID: exerciseID,
                name: name,
                metric: ProgressMetric(trackingTypeValue: exercise?.trackingTypeValue ?? "")
            )
        }
    }
}
