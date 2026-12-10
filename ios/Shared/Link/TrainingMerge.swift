import Foundation

/// Decides whether a received training state is taken over on this device (decision 0061).
enum TrainingMerge {
    /// A training that already ended here is ignored, so a late message can't start it again. A
    /// training that ended on the other device is always taken over. A running training replaces
    /// the one here if it was changed later, also if it is another training.
    /// - Parameters:
    ///   - current: The id of the training running on this device and when it was last changed,
    ///     `nil` if none runs.
    static func accepts(
        _ incoming: TrainingState, current: (id: UUID, changedAt: Date)?, ended: EndedTrainings
    ) -> Bool {
        if ended.contains(incoming.training.id) {
            return false
        }
        guard incoming.status == .running, let current else { return true }
        return incoming.changedAt > current.changedAt
    }
}
