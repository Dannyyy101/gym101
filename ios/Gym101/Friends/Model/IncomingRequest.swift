/// A friend request another user sent to the signed-in user.
struct IncomingRequest: Identifiable {
    let id: String
    let sender: Components.Schemas.UserSummary
}
