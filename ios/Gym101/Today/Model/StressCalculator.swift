import Foundation

/// Computes the stress of a day from its heart rates and heart rate variability (decision 0044).
enum StressCalculator {
    /// Earlier heart rate variability readings needed for the baseline.
    static let minimumBaselineReadings = 4
    /// How strongly a deviation moves a part's score, as in the recovery (decision 0039).
    static let sensitivity = RecoveryCalculator.sensitivity
    /// The longest a reading counts for a level, so gaps without readings add nothing.
    static let maximumHold: TimeInterval = 15 * 60
    /// Age at which a heart rate variability reading no longer moves the stress (decision 0085).
    static let variabilityLifetime: TimeInterval = 4 * 60 * 60

    /// The stress at each heart rate of the day. Each is scored from two parts: the heart rate
    /// against the resting heart rate baseline, and the latest heart rate variability against the
    /// mean of the earlier ones, fading with its age. A part without data is left out. `asleep`
    /// and `workouts` split the readings for the sleep and non-activity averages. `nil` without
    /// heart rates on the day or on fewer than 4 earlier variability readings.
    static func stress(
        heartRates: [HealthReading], variabilities: [HealthReading], earlierVariabilities: [HealthReading],
        restingHeartRateBaseline: Double?, asleep: DateInterval?, workouts: [DateInterval]
    ) -> Stress? {
        guard earlierVariabilities.count >= minimumBaselineReadings,
              let variabilityBaseline = HealthReading.mean(of: earlierVariabilities) else { return nil }
        let sortedVariabilities = variabilities.sorted { $0.date < $1.date }
        var latestVariability: HealthReading?
        var nextVariability = 0
        var readings: [StressReading] = []
        for heartRate in heartRates.sorted(by: { $0.date < $1.date }) {
            while nextVariability < sortedVariabilities.count, sortedVariabilities[nextVariability].date <= heartRate.date {
                latestVariability = sortedVariabilities[nextVariability]
                nextVariability += 1
            }
            let parts = [
                restingHeartRateBaseline.map { (heartRateScore(of: heartRate.value, baseline: $0), 1.0) },
                latestVariability.map { (fadedVariabilityScore(of: $0, at: heartRate.date, baseline: variabilityBaseline), 1.0) },
            ].compactMap { $0 }
            guard !parts.isEmpty else { continue }
            readings.append(StressReading(date: heartRate.date, score: Int(weightedMean(of: parts).rounded())))
        }
        guard !readings.isEmpty else { return nil }
        return Stress(
            readings: readings,
            latestVariability: sortedVariabilities.last,
            averageAsleep: average(of: readings.filter { asleep?.contains($0.date) == true }),
            averageOutsideWorkouts: average(
                of: readings.filter { reading in !workouts.contains { $0.contains(reading.date) } }
            )
        )
    }

    /// The opposite of the recovery part for the same comparison: 50 at the baseline.
    static func variabilityScore(of value: Double, baseline: Double) -> Double {
        100 - RecoveryCalculator.part(value: value, baseline: baseline)
    }

    /// The variability score of a reading at a later time: it moves evenly to the score at the
    /// baseline and reaches it after 4 hours.
    static func fadedVariabilityScore(of reading: HealthReading, at date: Date, baseline: Double) -> Double {
        let neutral = 100 - RecoveryCalculator.averagePart
        let remaining = max(1 - date.timeIntervalSince(reading.date) / variabilityLifetime, 0)
        return neutral + (variabilityScore(of: reading.value, baseline: baseline) - neutral) * remaining
    }

    /// 0 at the resting heart rate, more the higher the heart rate, within 0 to 100.
    static func heartRateScore(of value: Double, baseline: Double) -> Double {
        guard value > 0, baseline > 0 else { return 0 }
        return min(max(sensitivity * log(value / baseline), 0), 100)
    }

    /// The rounded mean score, `nil` without readings.
    static func average(of readings: [StressReading]) -> Int? {
        guard !readings.isEmpty else { return nil }
        return Int((Double(readings.map(\.score).reduce(0, +)) / Double(readings.count)).rounded())
    }

    /// Time spent in each level: a reading counts until the next one, the last until `end`, but at
    /// most 15 minutes each. Time before the first reading counts for no level.
    static func durations(of readings: [StressReading], until end: Date) -> [StressLevel: TimeInterval] {
        var durations: [StressLevel: TimeInterval] = [:]
        for (index, reading) in readings.enumerated() {
            let next = index + 1 < readings.count ? readings[index + 1].date : end
            durations[reading.level, default: 0] += min(max(next.timeIntervalSince(reading.date), 0), maximumHold)
        }
        return durations
    }

    private static func weightedMean(of parts: [(score: Double, weight: Double)]) -> Double {
        parts.reduce(0) { $0 + $1.score * $1.weight } / parts.reduce(0) { $0 + $1.weight }
    }
}
