/// What Apple Health says about the user, as the biological age needs it (decision 0086). A value is
/// `nil` if there isn't enough data for it.
struct BiologicalAgeValues {
    /// Age in years, with the part of the current year.
    let age: Double?
    /// `nil` if not set in Apple Health.
    let sex: ReferenceSex?
    /// ml/kg/min.
    let vo2Max: Double?
    /// Beats per minute.
    let restingHeartRate: Double?
    /// Steps per day.
    let steps: Double?
    /// Exercise minutes per day.
    let exerciseMinutes: Double?
    /// Overnight SDNN in milliseconds. Optional.
    let heartRateVariability: Double?
    /// Optional.
    let sleep: SleepPattern?
}
