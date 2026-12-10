import Foundation

/// One training of a schedule on a day.
struct ScheduledOccurrence: Hashable {
    /// The day the rule puts it on; it identifies the occurrence in its series.
    let originalDate: CalendarDay
    let date: CalendarDay
    let templateID: UUID
}
