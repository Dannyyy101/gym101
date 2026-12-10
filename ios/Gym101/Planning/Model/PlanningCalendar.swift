import Foundation

/// Puts the planned trainings, invitations and finished workouts on their days.
struct PlanningCalendar {
    private let plans: [PlannedTrainingRecord]
    private let invitations: [TrainingInvitationRecord]
    private let templateNames: [UUID: String]
    private let workoutsByDay: [CalendarDay: [WorkoutRecord]]

    init(
        plans: [PlannedTrainingRecord],
        invitations: [TrainingInvitationRecord],
        templates: [WorkoutTemplateRecord],
        workouts: [WorkoutRecord]
    ) {
        self.plans = plans
        self.invitations = invitations
        templateNames = Dictionary(templates.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first })
        workoutsByDay = Dictionary(grouping: workouts) { CalendarDay(date: $0.startedAt) }
    }

    func activities(on day: CalendarDay) -> DayActivities {
        let completed = (workoutsByDay[day] ?? []).sorted { $0.startedAt < $1.startedAt }
        let planned = ownEntries(on: day) + invitedEntries(on: day)
        return DayActivities(completed: completed, planned: open(planned, after: completed))
    }

    /// Plans whose template was deleted are left out.
    private func ownEntries(on day: CalendarDay) -> [PlannedEntry] {
        plans.flatMap { plan -> [PlannedEntry] in
            guard let schedule = plan.schedule else { return [] }
            return schedule.occurrences(on: day).compactMap { occurrence in
                templateNames[occurrence.templateID].map { name in
                    PlannedEntry(
                        plannedTrainingID: plan.id, occurrence: occurrence, templateName: name,
                        repeats: schedule.recurrence != nil, invitation: nil
                    )
                }
            }
        }
    }

    /// Declined invitations are left out.
    private func invitedEntries(on day: CalendarDay) -> [PlannedEntry] {
        invitations.flatMap { record -> [PlannedEntry] in
            let invitation = PlannedEntry.Invitation(hostUsername: record.hostUsername, status: record.status)
            guard !invitation.isDeclined, let content = record.content else { return [] }
            return content.schedule.occurrences(on: day).compactMap { occurrence in
                content.template(occurrence.templateID).map { template in
                    PlannedEntry(
                        plannedTrainingID: record.plannedTrainingID, occurrence: occurrence,
                        templateName: template.name, repeats: content.schedule.recurrence != nil, invitation: invitation
                    )
                }
            }
        }
    }

    /// The planned trainings no workout of the day was started from. Each workout counts once.
    private func open(_ planned: [PlannedEntry], after completed: [WorkoutRecord]) -> [PlannedEntry] {
        var open = planned
        for workout in completed {
            if let index = open.firstIndex(where: { $0.occurrence.templateID == workout.templateID }) {
                open.remove(at: index)
            }
        }
        return open
    }
}
