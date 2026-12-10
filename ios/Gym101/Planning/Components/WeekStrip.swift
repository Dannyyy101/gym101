import SwiftUI

/// The days around today as a strip that scrolls sideways, week by week, from Monday.
struct WeekStrip: View {
    private static let weeksBefore = 26
    private static let weeksAfter = 52
    private static let spacing: CGFloat = 6

    @Binding var selectedDay: CalendarDay
    let state: (CalendarDay) -> DayActivities.State
    @State private var shownWeek: CalendarDay?

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: Self.spacing) {
                ForEach(weeks, id: \.self) { monday in
                    week(startingOn: monday)
                        .containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned(limitBehavior: .alwaysByOne))
        .scrollPosition(id: $shownWeek)
        .frame(height: 80)
        .onAppear { shownWeek = shownWeek ?? monday(of: selectedDay) }
        .onChange(of: selectedDay) { shownWeek = monday(of: selectedDay) }
    }

    private var weeks: [CalendarDay] {
        let current = monday(of: .today)
        return (-Self.weeksBefore...Self.weeksAfter).map { current.adding(days: $0 * 7) }
    }

    private func week(startingOn monday: CalendarDay) -> some View {
        HStack(spacing: Self.spacing) {
            ForEach((0..<7).map { monday.adding(days: $0) }, id: \.self) { day in
                StripDayCell(day: day, state: state(day), isSelected: day == selectedDay) {
                    selectedDay = day
                }
            }
        }
    }

    private func monday(of day: CalendarDay) -> CalendarDay {
        day.adding(days: 1 - day.weekday)
    }
}
