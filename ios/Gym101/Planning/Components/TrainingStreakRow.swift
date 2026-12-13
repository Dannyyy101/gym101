import SwiftData
import SwiftUI

/// The training streak above the calendar: how many planned trainings in a row were done
/// (decision 0083). It reads its own data, so selecting a day in the calendar doesn't recount it.
struct TrainingStreakRow: View {
    @Query(filter: PlannedTrainingRecord.visible) private var plans: [PlannedTrainingRecord]
    @Query private var invitations: [TrainingInvitationRecord]
    @Query(filter: WorkoutTemplateRecord.visible) private var templates: [WorkoutTemplateRecord]
    @Query(filter: WorkoutRecord.visible) private var workouts: [WorkoutRecord]

    var body: some View {
        let count = streak.count
        HStack(spacing: 8) {
            Image(systemName: "flame.fill")
                .font(AppFont.iconMedium)
                .foregroundStyle(count > 0 ? AppColor.accent : AppColor.textMuted)
            Text("\(count)")
                .font(AppFont.displaySmall.monospacedDigit())
                .foregroundStyle(AppColor.text)
            Text(count == 1 ? "training in a row" : "trainings in a row")
                .font(AppFont.subheadline)
                .foregroundStyle(AppColor.textMuted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Streak: \(count) planned \(count == 1 ? "training" : "trainings") in a row")
    }

    private var streak: TrainingStreak {
        let calendar = PlanningCalendar(
            plans: plans, invitations: invitations, templates: templates, workouts: workouts,
            enduranceWorkouts: []
        )
        return TrainingStreak(calendar: calendar, firstDay: firstPlannedDay)
    }

    /// The earliest day any of the user's plans or invitations puts a training on.
    private var firstPlannedDay: CalendarDay? {
        let schedules = plans.compactMap(\.schedule) + invitations.compactMap { $0.content?.schedule }
        return schedules.map(\.firstDay).min()
    }
}
