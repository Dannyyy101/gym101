/// The medians among participants of the Apple Heart and Movement Study without cardiovascular
/// disease and COPD, read from the curves in figure S1 of "Development of Health Age".
extension ReferenceNorm {
    /// ml/kg/min.
    static let vo2Max = ReferenceNorm(
        male: [39.4, 38.2, 37.1, 35.9, 34.7, 33.5, 32.3, 31.1, 29.9, 28.7, 27.5, 26.4, 25.3],
        female: [29.7, 29.2, 28.7, 28.1, 27.6, 27.1, 26.6, 26.1, 25.6, 25.1, 24.6, 24.1, 23.6]
    )
    /// Beats per minute.
    static let restingHeartRate = ReferenceNorm(
        male: [64.0, 63.9, 64.1, 64.5, 64.7, 64.5, 64.2, 63.2, 61.8, 59.9, 58.5, 58.0, 57.8],
        female: [67.9, 67.4, 67.5, 67.6, 67.7, 67.3, 66.4, 65.0, 63.8, 62.9, 62.3, 61.6, 60.9]
    )
    /// Milliseconds (SDNN), overnight.
    static let heartRateVariability = ReferenceNorm(
        male: [49.9, 46.5, 43.1, 39.7, 36.7, 34.2, 31.9, 30.0, 28.6, 27.8, 27.3, 27.3, 28.2],
        female: [43.4, 41.6, 38.9, 36.3, 34.0, 32.0, 30.2, 28.7, 27.5, 26.2, 25.2, 24.5, 24.1]
    )
}
