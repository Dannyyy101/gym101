import Foundation

/// The Apple Health data of the last days, from which the summary of each day is computed
/// (decision 0039).
struct HealthHistory {
    /// Days before a day whose values form its baseline.
    static let baselineDays = 30

    let heartRates: [HealthReading]
    let heartRateVariabilities: [HealthReading]
    let restingHeartRates: [HealthReading]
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
        return DaySummary(
            day: day,
            strain: StrainCalculator.strain(of: readings(heartRates, on: day), maxHeartRate: maxHeartRate),
            recovery: recovery(of: day, night: night),
            night: night,
            activeEnergy: activeEnergy[day],
            workouts: workouts.filter { calendar.isDate($0.interval.start, inSameDayAs: day) }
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

    /// Mean heart rate variability of the night that ended on the day: while asleep, or from
    /// 20:00 to 8:00 without sleep data.
    private func heartRateVariability(of day: Date, night: Night?) -> Double? {
        let interval = night?.interval ?? nightWithoutSleepData(endingOn: day)
        return HealthReading.mean(of: heartRateVariabilities.filter { interval.contains($0.date) })
    }

    /// Mean resting heart rate Apple Health recorded on the day.
    private func restingHeartRate(of day: Date) -> Double? {
        HealthReading.mean(of: readings(restingHeartRates, on: day))
    }

    private func readings(_ readings: [HealthReading], on day: Date) -> [HealthReading] {
        readings.filter { calendar.isDate($0.date, inSameDayAs: day) }
    }

    private func nightWithoutSleepData(endingOn day: Date) -> DateInterval {
        let start = calendar.date(byAdding: .hour, value: -4, to: day) ?? day
        let end = calendar.date(byAdding: .hour, value: 8, to: day) ?? day
        return DateInterval(start: start, end: end)
    }
}
