import Foundation

/// The Apple Health data of the last days, from which the summary of each day is computed
/// (decision 0039).
struct HealthHistory {
    /// Days before a day whose values form its baseline.
    static let baselineDays = 30

    let heartRates: [HealthReading]
    let heartRateVariabilities: [HealthReading]
    let restingHeartRates: [HealthReading]
    let respiratoryRates: [HealthReading]
    /// As fractions, 0 to 1.
    let oxygenSaturations: [HealthReading]
    /// In degrees Celsius.
    let wristTemperatures: [HealthReading]
    let sleepSegments: [SleepSegment]
    let workouts: [WorkoutSummary]
    /// Active energy per start of day.
    let activeEnergy: [Date: Double]
    let maxHeartRate: Double

    private var calendar: Calendar {
        Calendar.current
    }

    /// Strain, recovery, and sleep of the day starting at `day`.
    func summary(of day: Date) -> DaySummary {
        let night = SleepNights.night(endingOn: day, from: sleepSegments)
        let strain = StrainCalculator.strain(of: readings(heartRates, on: day), maxHeartRate: maxHeartRate)
        let recovery = recovery(of: day, night: night)
        let workouts = workouts.filter { calendar.isDate($0.interval.start, inSameDayAs: day) }
        let stress = stress(of: day, night: night, workouts: workouts)
        return DaySummary(
            day: day,
            strain: strain,
            recovery: recovery,
            night: night,
            stress: stress,
            latestHeartRate: readings(heartRates, on: day).max { $0.date < $1.date },
            energy: energy(of: day, recovery: recovery, night: night, stress: stress, workouts: workouts),
            activeEnergy: activeEnergy[day],
            workouts: workouts,
            vitals: vitals(of: day)
        )
    }

    private func recovery(of day: Date, night: Night?) -> Recovery? {
        let earlierDays = (1...Self.baselineDays).compactMap { calendar.date(byAdding: .day, value: -$0, to: day) }
        return RecoveryCalculator.recovery(
            heartRateVariability: heartRateVariability(of: day, night: night),
            earlierHeartRateVariabilities: earlierDays.compactMap { earlierDay in
                heartRateVariability(of: earlierDay, night: SleepNights.night(endingOn: earlierDay, from: sleepSegments))
            },
            restingHeartRate: restingHeartRate(of: day),
            earlierRestingHeartRates: earlierDays.compactMap(restingHeartRate),
            sleepPerformance: night?.performance
        )
    }

    /// Stress from the day's heart rates and heart rate variability against the values of the 30
    /// days before.
    private func stress(of day: Date, night: Night?, workouts: [WorkoutSummary]) -> Stress? {
        let earlierDays = (1...Self.baselineDays).compactMap { calendar.date(byAdding: .day, value: -$0, to: day) }
        let start = earlierDays.last ?? day
        let end = calendar.date(byAdding: .day, value: 1, to: day) ?? day
        return StressCalculator.stress(
            heartRates: readings(heartRates, on: day),
            variabilities: heartRateVariabilities.filter { $0.date >= start && $0.date < end },
            earlierVariabilities: heartRateVariabilities.filter { $0.date >= start && $0.date < day },
            restingHeartRateBaseline: HealthReading.mean(
                of: earlierDays.compactMap(restingHeartRate).map { HealthReading(date: day, value: $0) }
            ),
            asleep: night?.interval,
            workouts: workouts.map(\.interval)
        )
    }

    /// Energy left after the stress and strain since waking up, or since 8:00 without sleep data
    /// (decision 0085).
    private func energy(
        of day: Date, recovery: Recovery?, night: Night?, stress: Stress?, workouts: [WorkoutSummary]
    ) -> Int? {
        let wakeUp = night?.wakeUp ?? nightWithoutSleepData(endingOn: day).end
        let heartRatesAwake = readings(heartRates, on: day).filter { $0.date >= wakeUp }
        return EnergyCalculator.energy(
            recovery: recovery,
            night: night,
            strain: StrainCalculator.strain(of: heartRatesAwake, maxHeartRate: maxHeartRate),
            stressReadings: (stress?.readings ?? []).filter { $0.date >= wakeUp },
            workouts: workouts.map(\.interval)
        )
    }

    /// Mean heart rate variability of the night that ended on the day: while asleep, or from
    /// 20:00 to 8:00 without sleep data.
    func heartRateVariability(of day: Date, night: Night?) -> Double? {
        let interval = night?.interval ?? nightWithoutSleepData(endingOn: day)
        return HealthReading.mean(of: heartRateVariabilities.filter { interval.contains($0.date) })
    }

    /// Mean resting heart rate Apple Health recorded on the day.
    func restingHeartRate(of day: Date) -> Double? {
        HealthReading.mean(of: readings(restingHeartRates, on: day))
    }

    private func readings(_ readings: [HealthReading], on day: Date) -> [HealthReading] {
        readings.filter { calendar.isDate($0.date, inSameDayAs: day) }
    }

    func nightWithoutSleepData(endingOn day: Date) -> DateInterval {
        let start = calendar.date(byAdding: .hour, value: -4, to: day) ?? day
        let end = calendar.date(byAdding: .hour, value: 8, to: day) ?? day
        return DateInterval(start: start, end: end)
    }
}
