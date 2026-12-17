/// Something the biological age can't be computed without (decision 0086), in the order it is shown.
enum BiologicalAgeRequirement: CaseIterable {
    case dateOfBirth
    /// The reference norms are for adults only.
    case adultAge
    case vo2Max
    case restingHeartRate
    case steps
    case exerciseMinutes
}
