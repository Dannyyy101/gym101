import SwiftUI

/// The completed trainings of every sport and the planned trainings of one day, or a rest day. "+"
/// plans a training on it.
struct DayActivitySection: View {
    let day: CalendarDay
    let activities: DayActivities
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            ForEach(activities.completed) { workout in
                CompletedTrainingRow(workout: workout)
            }
            ForEach(activities.endurance) { workout in
                EnduranceWorkoutRow(workout: workout, detail: detail(of: workout))
                    .card()
            }
            ForEach(activities.planned) { entry in
                PlannedTrainingRow(entry: entry)
            }
            if activities.state == .rest {
                restCard
            }
        }
    }

    private var header: some View {
        HStack {
            Text(DayTitle.of(day.localDate))
                .font(AppFont.displayMedium)
                .foregroundStyle(AppColor.text)
            Spacer()
            IconButton(systemImage: "plus", accessibilityLabel: "Plan Training", action: onAdd)
        }
    }

    /// E.g. "07:12 · 1:08:15".
    private func detail(of workout: EnduranceWorkout) -> String {
        "\(TimeFormat.time(workout.interval.start)) · \(EnduranceFormat.duration(workout.duration))"
    }

    private var restCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "bed.double.fill")
                .font(AppFont.iconMedium)
                .foregroundStyle(AppColor.textMuted)
            Text("Rest Day")
                .font(AppFont.headline)
                .foregroundStyle(AppColor.textMuted)
        }
        .card()
    }
}
