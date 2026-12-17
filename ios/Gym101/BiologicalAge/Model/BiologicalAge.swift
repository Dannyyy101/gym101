/// The user's biological age next to their actual one (decision 0086).
struct BiologicalAge {
    /// Age in years, with the part of the current year.
    let actualYears: Double
    /// Years the user's values add to the actual age, negative if they make the user younger.
    let gap: Double

    var years: Double {
        actualYears + gap
    }
}
