import Foundation

/// The nights with sleep data in a range of days.
struct RecordedNights {
    /// By start of the day on which the night ended.
    private let nights: [Date: Night]

    init(days: DayRange, segments: [SleepSegment]) {
        var nights: [Date: Night] = [:]
        var day = days.first
        while day <= days.last {
            nights[day] = SleepNights.night(endingOn: day, from: segments)
            guard let next = Calendar.current.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        self.nights = nights
    }

    /// The mean of the readings of each night that has some.
    func means(of readings: [HealthReading]) -> [Double] {
        nights.values.compactMap { night in
            let interval = night.interval
            return HealthReading.mean(of: readings.filter { interval.contains($0.date) })
        }
    }

    /// `nil` with fewer than 7 nights that follow another recorded night: regularity compares two
    /// nights in a row.
    var sleepPattern: SleepPattern? {
        let pairs = consecutiveNights
        guard pairs.count >= BiologicalAgeWindow.minimumDays,
              let regularity = SleepRegularity.index(of: pairs),
              let duration = BiologicalAgeWindow.mean(ofDailyValues: nights.values.map(\.asleepDuration)) else { return nil }
        return SleepPattern(regularity: regularity, hours: duration / 3600)
    }

    private var consecutiveNights: [(earlier: [ClosedRange<TimeInterval>], later: [ClosedRange<TimeInterval>])] {
        nights.compactMap { day, night in
            guard let dayBefore = Calendar.current.date(byAdding: .day, value: -1, to: day),
                  let nightBefore = nights[dayBefore] else { return nil }
            return (asleepTimes(of: nightBefore, endingOn: dayBefore), asleepTimes(of: night, endingOn: day))
        }
    }

    /// When the user was asleep, in seconds since the start of the night's window.
    private func asleepTimes(of night: Night, endingOn day: Date) -> [ClosedRange<TimeInterval>] {
        let windowStart = SleepNights.window(endingOn: day).start
        return night.segments.filter(\.stage.isAsleep).map { segment in
            let start = segment.interval.start.timeIntervalSince(windowStart)
            return start...(start + segment.interval.duration)
        }
    }
}
