extension TrackingType {
    var displayName: String {
        switch self {
        case .weightReps: "Weight × Reps"
        case .reps: "Reps"
        case .time: "Time"
        case .distance: "Distance"
        }
    }

    /// Display name of an API value, also for values this app version doesn't know.
    static func displayName(of value: String) -> String {
        TrackingType(rawValue: value)?.displayName ?? "Unknown"
    }
}
