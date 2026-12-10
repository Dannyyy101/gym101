import Foundation

/// What is trained when: once, or as a series with single occurrences changed or removed.
struct TrainingSchedule: Codable, Hashable {
    /// What takes place instead of one occurrence of a series.
    struct Replacement: Codable, Hashable {
        var date: CalendarDay
        var templateID: UUID
    }

    /// One occurrence of a series that differs from the rule.
    struct Exception: Codable, Hashable {
        /// The day the rule puts the occurrence on.
        var date: CalendarDay
        /// `nil` if the occurrence was removed.
        var replacement: Replacement?
    }

    var templateID: UUID
    /// The day of the training; for a series, the day it starts.
    var date: CalendarDay
    var recurrence: TrainingRecurrence?
    var exceptions: [Exception] = []
}
