import SwiftUI

/// A run, ride or swim: sport icon, name, a detail line, and distance and average on the right.
struct EnduranceWorkoutRow: View {
    let workout: EnduranceWorkout
    /// The line under the name, e.g. the start time or the date and duration.
    let detail: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: workout.sport.systemImage)
                .font(AppFont.iconMedium)
                .foregroundStyle(AppColor.text)
                .frame(width: 44, height: 44)
                .background(AppColor.line, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(workout.title)
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.text)
                Text(detail)
                    .font(AppFont.subheadline)
                    .foregroundStyle(AppColor.textMuted)
            }
            Spacer(minLength: 8)
            if let distance = workout.distanceInMeters, distance > 0 {
                totals(distance: distance)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func totals(distance: Double) -> some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(EnduranceFormat.distance(distance, of: workout.sport))
                .font(AppFont.headline.monospacedDigit())
                .foregroundStyle(AppColor.text)
            Text(EnduranceFormat.average(duration: workout.duration, distanceInMeters: distance, of: workout.sport))
                .font(AppFont.subheadline.monospacedDigit())
                .foregroundStyle(AppColor.textMuted)
        }
    }
}
