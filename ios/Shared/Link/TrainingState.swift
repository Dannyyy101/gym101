import Foundation

/// The state of a training as one device sends it to the other (decision 0061). Every change
/// sends the whole training; the newer `changedAt` wins.
struct TrainingState: Codable, Hashable {
    var training: RunningTraining
    var status: TrainingStatus
    /// When the training was last changed on the device that sent it.
    var changedAt: Date
    /// The exercises of the training, so the other device can show them.
    var exercises: [ExerciseSummary]
}
