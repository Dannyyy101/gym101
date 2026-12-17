import Foundation

/// The sleep regularity index: how likely the user is in the same state, asleep or awake, at the
/// same time on two days in a row. 100 is perfectly regular, 0 is random.
enum SleepRegularity {
    private static let dayLength: TimeInterval = 24 * 60 * 60

    /// The index over pairs of consecutive days, `nil` without pairs. Each day is its sleep, in
    /// seconds since the start of the day's window.
    static func index(of pairs: [(earlier: [ClosedRange<TimeInterval>], later: [ClosedRange<TimeInterval>])]) -> Double? {
        guard !pairs.isEmpty else { return nil }
        let shares = pairs.map { shareInSameState($0.earlier, $0.later) }
        return 200 * shares.reduce(0, +) / Double(shares.count) - 100
    }

    /// Share of the day, 0 to 1, in which both days are asleep or both are awake.
    private static func shareInSameState(
        _ earlier: [ClosedRange<TimeInterval>], _ later: [ClosedRange<TimeInterval>]
    ) -> Double {
        let asleepOnOneDay = duration(of: earlier) + duration(of: later) - 2 * overlap(of: earlier, and: later)
        return 1 - asleepOnOneDay / dayLength
    }

    private static func duration(of ranges: [ClosedRange<TimeInterval>]) -> TimeInterval {
        ranges.reduce(0) { $0 + $1.upperBound - $1.lowerBound }
    }

    private static func overlap(
        of first: [ClosedRange<TimeInterval>], and second: [ClosedRange<TimeInterval>]
    ) -> TimeInterval {
        first.reduce(0) { sum, range in
            sum + duration(of: second.filter { $0.overlaps(range) }.map { $0.clamped(to: range) })
        }
    }
}
