import Foundation

/// Puts the planned trainings, invitations and finished workouts of every sport on their days.
struct PlanningCalendar {
    private let plans: [PlannedTrainingRecord]
    private let invitations: [TrainingInvitationRecord]
    private let templates: [WorkoutTemplateRecord]
    private let templateNames: [UUID: String]
    private let workoutsByDay: [CalendarDay: [WorkoutRecord]]
    private let enduranceByDay: [CalendarDay: [EnduranceWorkout]]

    init(
        plans: [PlannedTrainingRecord],
        invitations: [TrainingInvitationRecord],
        templates: [WorkoutTemplateRecord],
        workouts: [WorkoutRecord],
        enduranceWorkouts: [EnduranceWorkout]
    ) {
        self.plans = plans
        self.invitations = invitations
        self.templates = templates
        templateNames = Dictionary(templates.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first })
        workoutsByDay = Dictionary(grouping: workouts) { CalendarDay(date: $0.startedAt) }
        enduranceByDay = Dictionary(grouping: enduranceWorkouts, by: \.day)
    }

    func activities(on day: CalendarDay) -> DayActivities {
        let completed = (workoutsByDay[day] ?? []).sorted { $0.startedAt < $1.startedAt }
        let planned = ownEntries(on: day) + invitedEntries(on: day)
        let endurance = (enduranceByDay[day] ?? []).sorted { $0.interval.start < $1.interval.start }
        return DayActivities(completed: completed, endurance: endurance, planned: open(planned, after: completed))
    }

    /// Every planned training of `day`, done or still open.
    func plannedEntries(on day: CalendarDay) -> [PlannedEntry] {
        ownEntries(on: day) + invitedEntries(on: day)
    }

    /// Plans whose template was deleted are left out.
    private func ownEntries(on day: CalendarDay) -> [PlannedEntry] {
        plans.flatMap { plan -> [PlannedEntry] in
            guard let schedule = plan.schedule else { return [] }
            return schedule.occurrences(on: day).compactMap { occurrence in
                templateNames[occurrence.templateID].map { name in
                    PlannedEntry(
                        plannedTrainingID: plan.id, occurrence: occurrence, templateName: name,
                        workoutTemplateID: occurrence.templateID, repeats: schedule.recurrence != nil, invitation: nil
                    )
                }
            }
        }
    }

    /// Declined invitations are left out. The user's copy of the friend's template counts, if
    /// there is one.
    private func invitedEntries(on day: CalendarDay) -> [PlannedEntry] {
        invitations.flatMap { record -> [PlannedEntry] in
            let invitation = PlannedEntry.Invitation(hostUsername: record.hostUsername, status: record.status)
            guard !invitation.isDeclined, let content = record.content else { return [] }
            return content.schedule.occurrences(on: day).compactMap { occurrence in
                content.template(occurrence.templateID).map { template in
                    let origin = TemplateOrigin(of: template)
                    let copy = origin.template(in: templates)
                    return PlannedEntry(
                        plannedTrainingID: record.plannedTrainingID, occurrence: occurrence,
                        templateName: copy?.name ?? template.name, workoutTemplateID: copy?.id ?? origin.id,
                        repeats: content.schedule.recurrence != nil, invitation: invitation
                    )
                }
            }
        }
    }

    /// The planned trainings no workout of the day was started from. Each workout counts once.
    private func open(_ planned: [PlannedEntry], after completed: [WorkoutRecord]) -> [PlannedEntry] {
        var open = planned
        for workout in completed {
            if let index = open.firstIndex(where: { $0.workoutTemplateID == workout.templateID }) {
                open.remove(at: index)
            }
        }
        return open
    }
}
