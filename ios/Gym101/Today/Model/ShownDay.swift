import Foundation

/// Which day the Today page shows (decision 0058). The calendar day starts at midnight, but its
/// night only exists once the user woke up. Until then, Today keeps showing the day before, so it
/// doesn't look as if the user hadn't slept.
enum ShownDay {
    /// The calendar day of `now` once its night is recorded or its night window has ended
    /// (18:00), otherwise the day before. `summaries` are oldest first, today last.
    static func today(in summaries: [DaySummary], at now: Date) -> DaySummary? {
        guard let calendarDay = summaries.last else { return nil }
        if hasStarted(calendarDay, at: now) {
            return calendarDay
        }
        return summaries.dropLast().last ?? calendarDay
    }

    /// Whether the user woke up on the day, or 18:00 has passed without a recorded night (no
    /// watch at night), after which the day starts anyway.
    private static func hasStarted(_ summary: DaySummary, at now: Date) -> Bool {
        summary.night != nil || now >= SleepNights.window(endingOn: summary.day).end
    }
}
