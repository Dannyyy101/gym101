import SwiftData
import SwiftUI

/// The progress of one exercise over the selected time range, from the finished workouts.
struct ExerciseProgressSheet: View {
    let exerciseID: UUID
    let name: String
    let metric: ProgressMetric
    /// Without a predicate; `ProgressHistory` skips deleted ones (decision 0028).
    @Query private var workouts: [WorkoutRecord]
    @Environment(\.dismiss) private var dismiss
    @State private var range = ProgressRange.thirtyDays

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                rangePicker
                progress
                Spacer(minLength: 0)
            }
            .padding(20)
            .pageBackground()
            .navigationTitle(name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var rangePicker: some View {
        Picker("Time Range", selection: $range) {
            ForEach(ProgressRange.allCases) { range in
                Text(range.title).tag(range)
            }
        }
        .pickerStyle(.segmented)
    }

    @ViewBuilder
    private var progress: some View {
        let interval = range.interval(endingAt: .now)
        let points = ProgressHistory.points(of: exerciseID, measuredBy: metric, in: interval, from: workouts)
        if points.isEmpty {
            emptyState
        } else {
            chart(of: points, in: interval)
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No Data",
            systemImage: "chart.xyaxis.line",
            description: Text("No finished workout with this exercise in this time range.")
        )
    }

    private func chart(of points: [ProgressPoint], in interval: DateInterval) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(metric.title)
                .font(AppFont.subheadlineStrong)
                .foregroundStyle(AppColor.textMuted)
            ProgressChart(points: points, interval: interval)
        }
        .card()
    }
}
