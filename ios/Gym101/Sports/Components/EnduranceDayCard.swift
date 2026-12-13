import SwiftUI

/// A run, ride or swim of the selected day, with whether it was posted to the Feed
/// (decision 0082).
struct EnduranceDayCard: View {
    let workout: EnduranceWorkout
    let isPosted: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            EnduranceWorkoutRow(workout: workout, detail: detail)
            if isPosted {
                RowDivider()
                postedLabel
            }
        }
        .card()
    }

    /// E.g. "07:12 · 1:08:15".
    private var detail: String {
        "\(TimeFormat.time(workout.interval.start)) · \(EnduranceFormat.duration(workout.duration))"
    }

    private var postedLabel: some View {
        Label("Posted to Feed", systemImage: "checkmark")
            .font(AppFont.subheadlineStrong)
            .foregroundStyle(AppColor.textMuted)
    }
}
