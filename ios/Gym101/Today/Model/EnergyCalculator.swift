import Foundation

/// Computes the energy left on a day (decision 0085).
enum EnergyCalculator {
    /// Points of energy a day of the highest strain uses up.
    static let strainCost = 50.0
    /// Points of energy an hour of the highest stress uses up.
    static let stressCostPerHour = 8.0
    /// Points of energy each point of the body score above or below the average adds or removes.
    static let bodyInfluence = 0.5

    /// The energy after waking up minus what stress and strain used since then, within 0 to 100 %.
    /// `stressReadings` and `strain` are those since waking up. `nil` without recovery and night.
    static func energy(
        recovery: Recovery?, night: Night?, strain: Strain, stressReadings: [StressReading], workouts: [DateInterval]
    ) -> Int? {
        guard let start = energyAfterWakingUp(recovery: recovery, night: night) else { return nil }
        let used = energyUsed(by: strain) + energyUsed(by: stressReadings, workouts: workouts)
        return Int(min(max(start - used, 0), 100).rounded())
    }

    /// The sleep score of the main sleep, more or less by how the body compares to its average, within 0 to 100.
    /// Without a night it is the recovery score, without recovery only the sleep score.
    static func energyAfterWakingUp(recovery: Recovery?, night: Night?) -> Double? {
        guard let night else { return recovery.map { Double($0.score) } }
        let adjustment = recovery.map { (bodyScore(of: $0) - RecoveryCalculator.averagePart) * bodyInfluence } ?? 0
        return min(max(Double(night.mainSleep.score) + adjustment, 0), 100)
    }

    /// Heart rate variability and resting heart rate against their averages, weighted as in the
    /// recovery: 50 at the average.
    static func bodyScore(of recovery: Recovery) -> Double {
        let variability = RecoveryCalculator.part(
            value: recovery.heartRateVariability, baseline: recovery.heartRateVariabilityBaseline
        )
        guard let heartRate = recovery.restingHeartRate, let heartRateBaseline = recovery.restingHeartRateBaseline else {
            return variability
        }
        // A lower resting heart rate is better, so the baseline is the value here.
        let restingHeartRate = RecoveryCalculator.part(value: heartRateBaseline, baseline: heartRate)
        let variabilityWeight = RecoveryCalculator.heartRateVariabilityWeight
        let heartRateWeight = RecoveryCalculator.restingHeartRateWeight
        return (variability * variabilityWeight + restingHeartRate * heartRateWeight) / (variabilityWeight + heartRateWeight)
    }

    /// Energy used by the strain.
    static func energyUsed(by strain: Strain) -> Double {
        strain.hasHeartRates ? strain.progress * strainCost : 0
    }

    /// Energy used by the stress outside workouts, whose effort the strain already counts. Each
    /// reading counts until the next one, at most 15 minutes; the last one counts nothing.
    static func energyUsed(by readings: [StressReading], workouts: [DateInterval]) -> Double {
        zip(readings, readings.dropFirst()).reduce(0) { cost, pair in
            let (reading, next) = pair
            guard !workouts.contains(where: { $0.contains(reading.date) }) else { return cost }
            let duration = min(next.date.timeIntervalSince(reading.date), StressCalculator.maximumHold)
            return cost + Double(reading.score) / 100 * stressCostPerHour * duration / 3600
        }
    }
}
