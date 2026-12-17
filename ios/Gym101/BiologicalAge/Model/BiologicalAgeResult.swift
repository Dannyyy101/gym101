/// The biological age, or what is missing to compute it.
enum BiologicalAgeResult {
    case available(BiologicalAge)
    /// Never empty.
    case missing([BiologicalAgeRequirement])
}
