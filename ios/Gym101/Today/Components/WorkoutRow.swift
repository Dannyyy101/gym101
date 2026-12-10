import SwiftUI

/// A workout of the day: activity, time, duration, and energy.
struct WorkoutRow: View {
    let workout: WorkoutSummary

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(workout.activityType.name)
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.text)
                Text("\(TimeFormat.time(workout.interval.start)) · \(TimeFormat.words(workout.interval.duration))")
                    .font(AppFont.subheadline)
                    .foregroundStyle(AppColor.textMuted)
            }
            Spacer()
            if let energy = workout.activeEnergy {
                Text("\(Int(energy.rounded())) kcal")
                    .font(AppFont.bodyStrong.monospacedDigit())
                    .foregroundStyle(AppColor.text)
            }
        }
    }
}
