/// The planned trainings the user did in a row, without skipping one (decision 0083).
///
/// A planned training whose day passed without a workout from its template ends the streak. Rest
/// days and today's open trainings don't. Pending invitations don't count.
struct TrainingStreak {
    /// Planned trainings done in a row up to today.
    let count: Int

    /// Goes back day by day from `today` to `firstDay`, the earliest day with a planned training.
    init(calendar: PlanningCalendar, firstDay: CalendarDay?, today: CalendarDay = .today) {
        count = firstDay.map { Self.count(in: calendar, from: today, backTo: $0) } ?? 0
    }

    private static func count(in calendar: PlanningCalendar, from today: CalendarDay, backTo firstDay: CalendarDay) -> Int {
        var count = 0
        var day = today
        while day >= firstDay {
            let progress = progress(on: day, in: calendar)
            if day < today, progress.open > 0 { break }
            count += progress.done
            day = day.adding(days: -1)
        }
        return count
    }

    /// How many of the day's counted planned trainings were done and how many are still open.
    private static func progress(on day: CalendarDay, in calendar: PlanningCalendar) -> (done: Int, open: Int) {
        let planned = calendar.plannedEntries(on: day).filter(counts)
        let openIDs = Set(calendar.activities(on: day).planned.map(\.id))
        let open = planned.filter { openIDs.contains($0.id) }.count
        return (planned.count - open, open)
    }

    /// The user's own trainings and the invitations they accepted; declined ones are never planned.
    private static func counts(_ entry: PlannedEntry) -> Bool {
        !(entry.invitation?.isPending ?? false)
    }
}
