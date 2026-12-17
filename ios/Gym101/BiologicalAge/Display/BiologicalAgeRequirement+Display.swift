extension BiologicalAgeRequirement {
    /// What the user needs to have, for the list of missing values.
    var title: String {
        switch self {
        case .dateOfBirth: "Date of birth"
        case .adultAge: "Age of 18 or older"
        case .vo2Max: "VO2 max in the last 30 days"
        case .restingHeartRate: "Resting heart rate on 7 of the last 60 days"
        case .steps: "Steps on 7 of the last 60 days"
        case .exerciseMinutes: "Exercise minutes on 7 of the last 60 days"
        }
    }
}
