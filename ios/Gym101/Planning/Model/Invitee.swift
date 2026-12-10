/// A friend invited to one of the user's planned trainings.
struct Invitee: Identifiable, Hashable {
    let userID: String
    let username: String
    let pictureURL: String?
    /// `InvitationStatus` API value.
    let status: String

    var id: String { userID }
}
