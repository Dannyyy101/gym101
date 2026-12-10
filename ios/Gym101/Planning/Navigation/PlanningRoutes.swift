import Foundation

/// Pushes one occurrence of one of the user's planned trainings.
struct PlannedTrainingRoute: Hashable {
    let plannedTrainingID: UUID
    let originalDate: CalendarDay
}

/// Pushes one occurrence of a friend's planned training the user is invited to.
struct InvitedTrainingRoute: Hashable {
    let plannedTrainingID: UUID
    let originalDate: CalendarDay
}
