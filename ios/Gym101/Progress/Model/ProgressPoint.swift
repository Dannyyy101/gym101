import Foundation

/// One point of the progress chart: the best value of one workout.
struct ProgressPoint: Identifiable {
    /// The workout's id.
    let id: UUID
    let date: Date
    let value: Double
}
