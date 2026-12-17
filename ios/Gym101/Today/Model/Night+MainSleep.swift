import Foundation

/// The main sleep of the night (decision 0085). A nap on the same day belongs to the same night
/// (decision 0039), but doesn't decide how the day started.
extension Night {
    /// Shortest time awake between two separate sleeps. After less, the same sleep continues.
    static let sleepSeparation: TimeInterval = 3 * 60 * 60

    /// The night without its naps.
    var mainSleep: Night {
        let main = longestSleep
        return Night(segments: segments.filter { Self.gap(between: $0.interval, and: main) < Self.sleepSeparation })
    }

    /// End of the main sleep.
    var wakeUp: Date {
        longestSleep.end
    }

    private var longestSleep: DateInterval {
        sleeps.max { $0.duration < $1.duration } ?? interval
    }

    /// The segments asleep, joined to one interval per sleep.
    private var sleeps: [DateInterval] {
        segments.filter(\.stage.isAsleep).map(\.interval).reduce(into: []) { sleeps, next in
            guard let last = sleeps.last, Self.gap(between: last, and: next) < Self.sleepSeparation else {
                sleeps.append(next)
                return
            }
            sleeps[sleeps.count - 1] = DateInterval(start: last.start, end: max(last.end, next.end))
        }
    }

    /// Time between two intervals, 0 if they touch or overlap.
    private static func gap(between first: DateInterval, and second: DateInterval) -> TimeInterval {
        max(second.start.timeIntervalSince(first.end), first.start.timeIntervalSince(second.end), 0)
    }
}
