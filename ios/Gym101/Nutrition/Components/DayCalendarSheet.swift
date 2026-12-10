import SwiftUI

/// The calendar that opens from the day button: a month of day pills with buttons to change the
/// month and to jump back to today.
struct DayCalendarSheet: View {
    @Binding var selectedDay: Date
    @Environment(\.dismiss) private var dismiss
    @State private var grid: MonthGrid

    init(selectedDay: Binding<Date>) {
        _selectedDay = selectedDay
        _grid = State(initialValue: MonthGrid(month: selectedDay.wrappedValue))
    }

    var body: some View {
        VStack(spacing: 14) {
            header
            weekdayRow
            CalendarMonthDays(grid: grid, selectedDay: $selectedDay) { dismiss() }
            Button("Today") {
                selectedDay = .now
                dismiss()
            }
            .buttonStyle(.plain)
            .font(AppFont.bodyStrong)
            .foregroundStyle(AppColor.text)
            .padding(.horizontal, 18)
            .padding(.vertical, 9)
            .background(AppColor.surface, in: Capsule())
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.top, 24)
        .padding(.bottom, 16)
        .background(AppColor.surface.ignoresSafeArea())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }

    private var header: some View {
        HStack {
            Text(grid.title)
                .font(AppFont.displaySmall)
                .foregroundStyle(AppColor.text)
            Spacer()
            HStack(spacing: 8) {
                IconButton(systemImage: "chevron.left", accessibilityLabel: "Previous month") {
                    grid = grid.shifted(by: -1)
                }
                IconButton(systemImage: "chevron.right", accessibilityLabel: "Next month") {
                    grid = grid.shifted(by: 1)
                }
            }
        }
    }

    private var weekdayRow: some View {
        HStack(spacing: 6) {
            ForEach(Array(grid.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textMuted)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}
