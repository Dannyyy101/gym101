/// Whether a training still runs or how it ended (decision 0061).
enum TrainingStatus: String, Codable {
    case running
    /// Saved as a workout with its checked-off sets.
    case finished
    /// Ended without saving anything.
    case discarded
}
