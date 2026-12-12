extension BodyPart {
    var displayName: String {
        switch self {
        case .chest: "Chest"
        case .shoulders: "Shoulders"
        case .neck: "Neck"
        case .traps: "Traps"
        case .lats: "Lats"
        case .upperBack: "Upper Back"
        case .lowerBack: "Lower Back"
        case .biceps: "Biceps"
        case .triceps: "Triceps"
        case .forearms: "Forearms"
        case .abs: "Abs"
        case .obliques: "Obliques"
        case .glutes: "Glutes"
        case .quadriceps: "Quadriceps"
        case .hamstrings: "Hamstrings"
        case .adductors: "Adductors"
        case .abductors: "Abductors"
        case .calves: "Calves"
        }
    }

    /// Display name of an API value, also for values this app version doesn't know.
    static func displayName(of value: String) -> String {
        BodyPart(rawValue: value)?.displayName ?? "Unknown"
    }

    /// Sorts API values in the order of `allCases`; unknown values go last.
    static func sortedValues(_ values: some Sequence<String>) -> [String] {
        let order = Dictionary(uniqueKeysWithValues: allCases.enumerated().map { ($1.rawValue, $0) })
        return values.sorted { (order[$0] ?? .max, $0) < (order[$1] ?? .max, $1) }
    }
}
