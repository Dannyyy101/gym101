import SwiftUI

/// A workout of the day: activity, time, duration, and energy.
struct WorkoutRow: View {
    let workout: WorkoutSummary

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(workout.activityType.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColor.text)
                Text("\(TimeFormat.time(workout.interval.start)) · \(TimeFormat.words(workout.interval.duration))")
                    .font(.system(size: 13))
                    .foregroundStyle(AppColor.textMuted)
            }
            Spacer()
            if let energy = workout.activeEnergy {
                Text("\(Int(energy.rounded())) kcal")
                    .font(.system(size: 15, weight: .medium).monospacedDigit())
                    .foregroundStyle(AppColor.text)
            }
        }
    }
}
