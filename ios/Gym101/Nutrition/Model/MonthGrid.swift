import Foundation

/// The days of one month laid out in weeks, starting with the calendar's first weekday.
struct MonthGrid {
    let month: Date
    private let calendar: Calendar

    init(month: Date, calendar: Calendar = .current) {
        self.calendar = calendar
        self.month = calendar.dateInterval(of: .month, for: month)?.start ?? month
    }

    /// The month shifted by `months`.
    func shifted(by months: Int) -> MonthGrid {
        MonthGrid(month: calendar.date(byAdding: .month, value: months, to: month) ?? month, calendar: calendar)
    }

    /// Short weekday names in the order of the columns.
    var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let offset = calendar.firstWeekday - 1
        return Array(symbols[offset...] + symbols[..<offset])
    }

    /// One entry per cell: `nil` for the empty cells before the first day, then every day.
    var cells: [Date?] {
        let first = calendar.component(.weekday, from: month)
        let leading = (first - calendar.firstWeekday + 7) % 7
        let count = calendar.range(of: .day, in: .month, for: month)?.count ?? 0
        let days = (0..<count).map { calendar.date(byAdding: .day, value: $0, to: month) }
        return Array(repeating: nil, count: leading) + days
    }

    /// The month and year as a title, e.g. "December 2026".
    var title: String {
        month.formatted(.dateTime.month(.wide).year())
    }
}
