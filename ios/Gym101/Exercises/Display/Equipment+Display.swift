extension Equipment {
    var displayName: String {
        switch self {
        case .barbell: "Barbell"
        case .dumbbell: "Dumbbell"
        case .cable: "Cable"
        case .machine: "Machine"
        case .bodyweight: "Bodyweight"
        case .kettlebell: "Kettlebell"
        case .band: "Band"
        case .other: "Other"
        }
    }

    /// Display name of an API value, also for values this app version doesn't know.
    static func displayName(of value: String) -> String {
        Equipment(rawValue: value)?.displayName ?? "Unknown"
    }
}
