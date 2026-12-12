import Foundation

/// The time ranges the progress chart can show.
enum ProgressRange: CaseIterable, Identifiable {
    case thirtyDays
    case threeMonths
    case year

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .thirtyDays: "30 Days"
        case .threeMonths: "3 Months"
        case .year: "1 Year"
        }
    }

    /// The range's span of time ending at `end`.
    func interval(endingAt end: Date, calendar: Calendar = .current) -> DateInterval {
        let start = calendar.date(byAdding: offset, to: end) ?? end
        return DateInterval(start: start, end: end)
    }

    private var offset: DateComponents {
        switch self {
        case .thirtyDays: DateComponents(day: -30)
        case .threeMonths: DateComponents(month: -3)
        case .year: DateComponents(year: -1)
        }
    }
}
