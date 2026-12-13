import SwiftData
import SwiftUI

/// The training calendar at the top of the Training page: the week strip and the trainings of the
/// selected day (decision 0063). All sports share it (decision 0081).
struct TrainingPlanningSection: View {
    /// Runs, rides and swims from Apple Health.
    let enduranceWorkouts: [EnduranceWorkout]
    @Query(filter: PlannedTrainingRecord.visible) private var plans: [PlannedTrainingRecord]
    @Query private var invitations: [TrainingInvitationRecord]
    @Query(filter: WorkoutTemplateRecord.visible) private var templates: [WorkoutTemplateRecord]
    @Query(filter: WorkoutRecord.visible) private var workouts: [WorkoutRecord]
    @Environment(AuthSession.self) private var auth
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedDay = CalendarDay.today
    @State private var isPlanning = false

    var body: some View {
        let calendar = PlanningCalendar(
            plans: plans, invitations: invitations, templates: templates, workouts: workouts,
            enduranceWorkouts: enduranceWorkouts
        )
        VStack(alignment: .leading, spacing: 20) {
            WeekStrip(selectedDay: $selectedDay) { calendar.activities(on: $0).state }
            DayActivitySection(day: selectedDay, activities: calendar.activities(on: selectedDay)) {
                isPlanning = true
            }
        }
        .sheet(isPresented: $isPlanning) {
            PlanTrainingSheet(day: selectedDay)
        }
        .task(id: scenePhase) {
            if scenePhase == .active {
                await refreshInvitations()
            }
        }
    }

    private func refreshInvitations() async {
        let client = APIClientFactory.makeClient(tokenProvider: auth.tokenProvider)
        await InvitationRefresher(service: .init(client: client), context: modelContext).refresh()
    }
}
