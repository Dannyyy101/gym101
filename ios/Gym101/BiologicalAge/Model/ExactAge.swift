import Foundation

/// The age of a person in years, with the part of the current year, e.g. 24.3.
enum ExactAge {
    static func years(from birthday: Date, to date: Date) -> Double? {
        let calendar = Calendar.current
        guard let wholeYears = calendar.dateComponents([.year], from: birthday, to: date).year,
              let lastBirthday = calendar.date(byAdding: .year, value: wholeYears, to: birthday),
              let nextBirthday = calendar.date(byAdding: .year, value: wholeYears + 1, to: birthday) else { return nil }
        return Double(wholeYears) + date.timeIntervalSince(lastBirthday) / nextBirthday.timeIntervalSince(lastBirthday)
    }
}
