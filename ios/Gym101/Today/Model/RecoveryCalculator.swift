import Foundation

/// Computes the recovery of a day (decision 0039).
enum RecoveryCalculator {
    /// Nights with heart rate variability needed before the first recovery.
    static let minimumBaselineNights = 4
    /// How strongly a deviation from the baseline moves a part's score: 10 % above the baseline
    /// gives about 61 of 100, 10 % below about 37.
    static let sensitivity = 120.0
    /// A part's score at the baseline.
    static let averagePart = 50.0
    static let heartRateVariabilityWeight = 0.5
    static let restingHeartRateWeight = 0.2
    static let sleepWeight = 0.3

    /// The recovery from last night's heart rate variability and the day's resting heart rate,
    /// each compared to the values of the days before, and last night's sleep. Parts without data
    /// are left out and the others weigh more. `nil` without heart rate variability last night or
    /// on fewer than 4 nights before.
    static func recovery(
        heartRateVariability: Double?,
        earlierHeartRateVariabilities: [Double],
        restingHeartRate: Double?,
        earlierRestingHeartRates: [Double],
        sleepPerformance: Double?
    ) -> Recovery? {
        guard let heartRateVariability, earlierHeartRateVariabilities.count >= minimumBaselineNights,
              let variabilityBaseline = mean(of: earlierHeartRateVariabilities) else { return nil }
        let restingBaseline = mean(of: earlierRestingHeartRates)
        var parts = [(score: part(value: heartRateVariability, baseline: variabilityBaseline), weight: heartRateVariabilityWeight)]
        if let restingHeartRate, let restingBaseline {
            // A lower resting heart rate is better, so the baseline is the value here.
            parts.append((part(value: restingBaseline, baseline: restingHeartRate), restingHeartRateWeight))
        }
        if let sleepPerformance {
            parts.append((sleepPerformance * 100, sleepWeight))
        }
        return Recovery(
            score: Int(weightedMean(of: parts).rounded()),
            heartRateVariability: heartRateVariability,
            heartRateVariabilityBaseline: variabilityBaseline,
            restingHeartRate: restingHeartRate,
            restingHeartRateBaseline: restingBaseline,
            sleepPerformance: sleepPerformance
        )
    }

    /// 50 at the baseline, more above it, less below it, within 0 to 100.
    static func part(value: Double, baseline: Double) -> Double {
        guard value > 0, baseline > 0 else { return averagePart }
        return min(max(averagePart + sensitivity * log(value / baseline), 0), 100)
    }

    private static func weightedMean(of parts: [(score: Double, weight: Double)]) -> Double {
        let totalWeight = parts.reduce(0) { $0 + $1.weight }
        return parts.reduce(0) { $0 + $1.score * $1.weight } / totalWeight
    }

    private static func mean(of values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }
}
