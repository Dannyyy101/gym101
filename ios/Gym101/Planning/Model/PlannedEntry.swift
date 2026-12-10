import Foundation

/// One planned training of a day, the user's own or a friend's they are invited to.
struct PlannedEntry: Identifiable, Hashable {
    struct Invitation: Hashable {
        let hostUsername: String
        /// `InvitationStatus` API value.
        let status: String

        var isPending: Bool { status == "pending" }
        var isDeclined: Bool { status == "declined" }
    }

    let plannedTrainingID: UUID
    let occurrence: ScheduledOccurrence
    let templateName: String
    /// The user's template a workout of this training is started from.
    let workoutTemplateID: UUID
    /// Whether it is part of a series.
    let repeats: Bool
    /// `nil` for the user's own planned trainings.
    let invitation: Invitation?

    var id: String { "\(plannedTrainingID)-\(occurrence.originalDate.apiValue)" }
}
