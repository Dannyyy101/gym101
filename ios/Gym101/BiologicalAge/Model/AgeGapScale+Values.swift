/// The scales of the values behind the biological age (decision 0086). All except sleep and strength
/// training are from Apple's paper "Development of Health Age", tables 2 and 3.
extension AgeGapScale {
    /// ml/kg/min above the median for age and sex.
    static let vo2Max = AgeGapScale(
        neutral: 0, younger: Limit(value: 13, years: -4), older: Limit(value: -13, years: 4)
    )
    /// Beats per minute above the median for age and sex.
    static let restingHeartRate = AgeGapScale(
        neutral: 0, younger: Limit(value: -10, years: -1), older: Limit(value: 16, years: 3)
    )
    /// Steps per day.
    static let steps = AgeGapScale(
        neutral: 6000, younger: Limit(value: 13000, years: -1.5), older: Limit(value: 2000, years: 4)
    )
    /// Exercise minutes per day.
    static let exerciseMinutes = AgeGapScale(
        neutral: 20, younger: Limit(value: 90, years: -2), older: Limit(value: 5, years: 2)
    )
    /// Milliseconds (SDNN) above the median for age and sex.
    static let heartRateVariability = AgeGapScale(
        neutral: 0, younger: Limit(value: 20, years: -1), older: Limit(value: -9, years: 2)
    )
    /// Sleep regularity index: median and quartiles of the UK Biobank.
    static let sleepRegularity = AgeGapScale(
        neutral: 81, younger: Limit(value: 86.3, years: -1), older: Limit(value: 73.8, years: 1.7)
    )
    /// Hours asleep per night.
    static let sleepHours = AgeGapScale(
        neutral: 7, younger: Limit(value: 7.5, years: -0.5), older: Limit(value: 6, years: 0.8)
    )
    /// Minutes of strength training per week.
    static let strengthMinutes = AgeGapScale(
        neutral: 0, younger: Limit(value: 40, years: -1), older: nil
    )
}
