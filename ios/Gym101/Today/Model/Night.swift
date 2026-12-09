import Foundation

/// The sleep of one night, from one source (decision 0039).
struct Night {
    /// Sleep the body needs per night.
    static let sleepNeed: TimeInterval = 8 * 60 * 60

    /// In order, not overlapping.
    let segments: [SleepSegment]

    /// From going to bed (or falling asleep) to getting up.
    var interval: DateInterval {
        let start = segments.map(\.interval.start).min() ?? .now
        let end = segments.map(\.interval.end).max() ?? start
        return DateInterval(start: start, end: end)
    }

    /// Time actually asleep, all stages together.
    var asleepDuration: TimeInterval {
        segments.filter(\.stage.isAsleep).reduce(0) { $0 + $1.interval.duration }
    }

    /// Time spent in one stage.
    func duration(of stage: SleepStage) -> TimeInterval {
        segments.filter { $0.stage == stage }.reduce(0) { $0 + $1.interval.duration }
    }

    /// Whether the source recorded stages (REM, core, deep), as Apple Watch does.
    var hasStages: Bool {
        segments.contains { [.rem, .core, .deep].contains($0.stage) }
    }

    /// Share of the sleep need that was slept, 0 to 1.
    var performance: Double {
        min(asleepDuration / Self.sleepNeed, 1)
    }
}
