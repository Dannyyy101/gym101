import Foundation

/// Reads the values behind the biological age from Apple Health (decision 0086).
struct BiologicalAgeLoader {
    let store: HealthStore

    func values(at now: Date = .now) async throws -> BiologicalAgeValues {
        let days = BiologicalAgeWindow.days(before: now)
        async let vo2Max = vo2Max(before: now)
        async let restingHeartRates = restingHeartRates(in: days)
        async let steps = store.dailyTotals(of: .steps, in: days)
        async let exerciseTimes = store.dailyTotals(of: .exerciseTime, in: days)
        async let variabilities = readings(of: .heartRateVariability, in: nightInterval(of: days))
        async let sleepSamples = store.samples(of: .sleep, in: nightInterval(of: days))
        let nights = RecordedNights(days: days, segments: SleepSegment.segments(from: try await sleepSamples))
        return BiologicalAgeValues(
            age: store.birthday().flatMap { ExactAge.years(from: $0, to: now) },
            sex: store.referenceSex(),
            vo2Max: try await vo2Max,
            restingHeartRate: BiologicalAgeWindow.mean(ofDailyValues: Array(try await restingHeartRates.values)),
            steps: BiologicalAgeWindow.mean(ofDailyValues: try await steps.map(\.value)),
            exerciseMinutes: Self.exerciseMinutes(
                of: try await exerciseTimes, wornDays: Set(try await restingHeartRates.keys)
            ),
            heartRateVariability: BiologicalAgeWindow.mean(
                ofDailyValues: nights.means(of: try await variabilities)
            ),
            sleep: nights.sleepPattern
        )
    }

    /// Mean of the last 30 days, `nil` without a value.
    private func vo2Max(before now: Date) async throws -> Double? {
        HealthReading.mean(of: try await readings(of: .vo2Max, in: BiologicalAgeWindow.vo2MaxInterval(before: now)))
    }

    /// The mean resting heart rate of each day that has one, by start of day.
    private func restingHeartRates(in days: DayRange) async throws -> [Date: Double] {
        let readings = try await readings(of: .restingHeartRate, in: days.interval)
        return Dictionary(grouping: readings) { Calendar.current.startOfDay(for: $0.date) }
            .compactMapValues(HealthReading.mean)
    }

    /// Mean exercise minutes of the days on which Apple Watch was worn, i.e. recorded a resting heart
    /// rate or exercise. Apple Health has no value for a day without exercise, so a worn day without
    /// one counts 0.
    private static func exerciseMinutes(of totals: [(day: Date, value: Double)], wornDays: Set<Date>) -> Double? {
        let daysWithoutExercise = wornDays.subtracting(totals.map(\.day))
        return BiologicalAgeWindow.mean(ofDailyValues: totals.map(\.value) + daysWithoutExercise.map { _ in 0 })
    }

    private func readings(of type: HealthDataType, in interval: DateInterval) async throws -> [HealthReading] {
        HealthReading.readings(from: try await store.samples(of: type, in: interval), in: type.unit)
    }

    /// From the start of the first day's night to the end of the last day's.
    private func nightInterval(of days: DayRange) -> DateInterval {
        DateInterval(
            start: SleepNights.window(endingOn: days.first).start,
            end: SleepNights.window(endingOn: days.last).end
        )
    }
}
