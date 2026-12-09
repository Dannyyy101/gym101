import Foundation

/// Reads the Apple Health data of the last days and computes the summary of each day.
struct HealthSummaryLoader {
    /// Days shown on the pages, today included.
    static let shownDays = 7

    let store: HealthStore

    /// The summaries of the last 7 days, oldest first, today last.
    func summaries(endingOn today: Date = .now) async throws -> [DaySummary] {
        let shown = days(count: Self.shownDays, endingOn: today)
        let history = try await history(shownDays: shown)
        return shown.map(history.summary)
    }

    /// One query per type: heart rates, workouts, and energy for the shown days; sleep and the
    /// vitals also for the 30 days before, for the baselines.
    private func history(shownDays: [Date]) async throws -> HealthHistory {
        let shownRange = DayRange(from: shownDays.first ?? .now, through: shownDays.last ?? .now)
        let firstBaselineDay = Calendar.current.date(byAdding: .day, value: -HealthHistory.baselineDays, to: shownRange.first)
            ?? shownRange.first
        let baselineInterval = DateInterval(
            start: SleepNights.window(endingOn: firstBaselineDay).start, end: shownRange.interval.end
        )
        async let heartRates = store.samples(of: .heartRate, in: shownRange.interval)
        async let variabilities = store.samples(of: .heartRateVariability, in: baselineInterval)
        async let restingHeartRates = store.samples(of: .restingHeartRate, in: baselineInterval)
        async let respiratoryRates = store.samples(of: .respiratoryRate, in: baselineInterval)
        async let oxygenSaturations = store.samples(of: .oxygenSaturation, in: baselineInterval)
        async let wristTemperatures = store.samples(of: .wristTemperature, in: baselineInterval)
        async let sleep = store.samples(of: .sleep, in: baselineInterval)
        async let workouts = store.samples(of: .workout, in: shownRange.interval)
        async let activeEnergy = store.dailyTotals(of: .activeEnergy, in: shownRange)
        return HealthHistory(
            heartRates: HealthReading.readings(from: try await heartRates, in: HealthDataType.heartRate.unit),
            heartRateVariabilities: HealthReading.readings(
                from: try await variabilities, in: HealthDataType.heartRateVariability.unit
            ),
            restingHeartRates: HealthReading.readings(
                from: try await restingHeartRates, in: HealthDataType.restingHeartRate.unit
            ),
            respiratoryRates: HealthReading.readings(
                from: try await respiratoryRates, in: HealthDataType.respiratoryRate.unit
            ),
            oxygenSaturations: HealthReading.readings(
                from: try await oxygenSaturations, in: HealthDataType.oxygenSaturation.unit
            ),
            wristTemperatures: HealthReading.readings(
                from: try await wristTemperatures, in: HealthDataType.wristTemperature.unit
            ),
            sleepSegments: SleepSegment.segments(from: try await sleep),
            workouts: WorkoutSummary.summaries(from: try await workouts),
            activeEnergy: Dictionary(try await activeEnergy.map { ($0.day, $0.value) }, uniquingKeysWith: +),
            maxHeartRate: MaxHeartRate.estimate(age: store.age())
        )
    }

    /// Starts of the last `count` days, oldest first, the day of `today` last.
    private func days(count: Int, endingOn today: Date) -> [Date] {
        let calendar = Calendar.current
        let last = calendar.startOfDay(for: today)
        return (0..<count).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: last) }
    }
}
