import Foundation

/// What Apple Watch needs to know about an exercise to show it in a training (decision 0061).
struct ExerciseSummary: Codable, Hashable, Identifiable {
    var id: UUID
    var name: String
    /// `TrackingType` API value, e.g. "weight_reps"; it decides which values a set has.
    var trackingType: String
}
