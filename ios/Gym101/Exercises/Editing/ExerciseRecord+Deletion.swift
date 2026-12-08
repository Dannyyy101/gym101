import Foundation

extension ExerciseRecord {
    /// Whether the user with `serverUserID` may delete this exercise: only its creator may
    /// (decision 0024). An exercise the server doesn't have yet was created on this device.
    /// While the user's id is unknown, only those can be deleted.
    func canBeDeleted(by serverUserID: UUID?) -> Bool {
        guard let creatorID else {
            return pendingChange == .create
        }
        return creatorID == serverUserID
    }
}
