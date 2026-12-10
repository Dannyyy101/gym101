import SwiftUI

/// A finished workout of the selected day.
struct CompletedTrainingRow: View {
    let workout: WorkoutRecord

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(AppFont.iconMedium)
                .foregroundStyle(AppColor.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text(workout.name)
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.text)
                Text("\(TimeFormat.time(workout.startedAt)) · \(duration)")
                    .font(AppFont.subheadline)
                    .foregroundStyle(AppColor.textMuted)
            }
            Spacer()
        }
        .card()
    }

    private var duration: String {
        TimeFormat.words(workout.endedAt.timeIntervalSince(workout.startedAt))
    }
}
