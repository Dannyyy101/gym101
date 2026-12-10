import SwiftUI

/// One day of the calendar: a rounded pill with the day number. The selected day is filled, today
/// has a border, days after today are dimmed, and a dot marks days with tracked food.
struct CalendarDayCell: View {
    let day: Date
    let isSelected: Bool
    let hasEntries: Bool
    let action: () -> Void

    private var isToday: Bool { Calendar.current.isDateInToday(day) }
    private var isFuture: Bool { day > .now }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Text("\(Calendar.current.component(.day, from: day))")
                    .font((isSelected ? AppFont.bodyStrong : AppFont.body).monospacedDigit())
                Circle()
                    .fill(hasEntries ? dotColor : .clear)
                    .frame(width: 4, height: 4)
            }
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(isSelected ? AppColor.accent : AppColor.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(borderColor, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .disabled(isFuture)
    }

    private var textColor: Color {
        if isSelected { return AppColor.onAccent }
        return isFuture ? AppColor.textMuted.opacity(0.5) : AppColor.text
    }

    private var dotColor: Color {
        isSelected ? AppColor.onAccent : AppColor.carbohydrates
    }

    /// Only today has an outline, so it stands out among the other days.
    private var borderColor: Color {
        isToday ? AppColor.accent : .clear
    }
}
