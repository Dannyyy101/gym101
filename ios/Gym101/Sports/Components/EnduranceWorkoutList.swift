import SwiftUI

/// Runs, rides or swims in one card, each with its date and time.
struct EnduranceWorkoutList: View {
    let workouts: [EnduranceWorkout]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(workouts.enumerated()), id: \.element.id) { index, workout in
                if index > 0 {
                    RowDivider()
                }
                EnduranceWorkoutRow(workout: workout, detail: detail(of: workout))
                    .padding(.vertical, 12)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity)
        .background(AppColor.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    /// E.g. "Wed, 9 Dec · 35:47".
    private func detail(of workout: EnduranceWorkout) -> String {
        let date = workout.interval.start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        return "\(date) · \(EnduranceFormat.duration(workout.duration))"
    }
}
