/// The value of an exercise that its progress is measured by, depending on its tracking type:
/// the best set of each workout counts.
enum ProgressMetric {
    case heaviestWeight
    case mostReps
    case longestDuration
    case farthestDistance

    /// The metric of an exercise's tracking type. Unknown types count as weight and reps.
    init(trackingTypeValue: String) {
        switch TrackingType(rawValue: trackingTypeValue) ?? .weightReps {
        case .weightReps: self = .heaviestWeight
        case .reps: self = .mostReps
        case .time: self = .longestDuration
        case .distance: self = .farthestDistance
        }
    }

    /// What the chart shows, with its unit.
    var title: String {
        switch self {
        case .heaviestWeight: "Heaviest weight (kg)"
        case .mostReps: "Most reps"
        case .longestDuration: "Longest time (sec)"
        case .farthestDistance: "Farthest distance (meters)"
        }
    }

    /// The set's value for this metric, `nil` if the set doesn't have one.
    func value(of set: WorkoutSetValue) -> Double? {
        switch self {
        case .heaviestWeight: set.weightKg
        case .mostReps: set.reps.map(Double.init)
        case .longestDuration: set.durationSeconds.map(Double.init)
        case .farthestDistance: set.distanceMeters
        }
    }
}
