import Foundation

/// Finds the night that belongs to a day in the sleep segments (decision 0039).
enum SleepNights {
    /// Hour of the previous day at which the night of a day starts; it ends at the same hour of
    /// the day itself.
    static let windowStartHour = 18

    /// The sleep that ends between 18:00 the evening before and 18:00 on `day`, from the source
    /// with the most time asleep, so sleep recorded by iPhone and Apple Watch isn't counted
    /// twice. `nil` if there is none.
    static func night(endingOn day: Date, from segments: [SleepSegment]) -> Night? {
        let window = window(endingOn: day)
        let inWindow = segments.filter { window.contains($0.interval.end) && $0.interval.end != window.end }
        guard let source = sourceWithMostSleep(in: inWindow) else { return nil }
        let night = inWindow.filter { $0.sourceID == source }.sorted { $0.interval.start < $1.interval.start }
        return Night(segments: night)
    }

    /// From 18:00 the day before to 18:00 on the day.
    static func window(endingOn day: Date) -> DateInterval {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: day)
        let end = calendar.date(byAdding: .hour, value: windowStartHour, to: start) ?? start
        let windowStart = calendar.date(byAdding: .day, value: -1, to: end) ?? end
        return DateInterval(start: windowStart, end: end)
    }

    private static func sourceWithMostSleep(in segments: [SleepSegment]) -> String? {
        let asleep = Dictionary(grouping: segments.filter(\.stage.isAsleep), by: \.sourceID)
            .mapValues { $0.reduce(0) { $0 + $1.interval.duration } }
        return asleep.max { $0.value < $1.value }?.key
    }
}
