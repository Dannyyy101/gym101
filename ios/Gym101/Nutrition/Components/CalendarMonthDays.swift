import SwiftData
import SwiftUI

/// The days of one month as pills. Loads which days have tracked food.
struct CalendarMonthDays: View {
    let grid: MonthGrid
    @Binding var selectedDay: Date
    let onPick: () -> Void
    @Query private var entries: [FoodEntryRecord]

    init(grid: MonthGrid, selectedDay: Binding<Date>, onPick: @escaping () -> Void) {
        self.grid = grid
        _selectedDay = selectedDay
        self.onPick = onPick
        let monthEnd = Calendar.current.date(byAdding: .month, value: 1, to: grid.month) ?? grid.month
        let interval = DayRange(from: grid.month, through: monthEnd.addingTimeInterval(-1)).interval
        let start = interval.start
        let end = interval.end
        _entries = Query(filter: #Predicate<FoodEntryRecord> {
            ($0.pendingChangeValue == nil || $0.pendingChangeValue != "delete") && $0.eatenAt >= start && $0.eatenAt < end
        })
    }

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 6) {
            ForEach(Array(grid.cells.enumerated()), id: \.offset) { _, cell in
                if let day = cell {
                    CalendarDayCell(
                        day: day,
                        isSelected: Calendar.current.isDate(day, inSameDayAs: selectedDay),
                        hasEntries: daysWithEntries.contains(Calendar.current.startOfDay(for: day))
                    ) {
                        selectedDay = day
                        onPick()
                    }
                } else {
                    Color.clear.frame(height: 48)
                }
            }
        }
    }

    private var daysWithEntries: Set<Date> {
        Set(entries.map { Calendar.current.startOfDay(for: $0.eatenAt) })
    }
}
