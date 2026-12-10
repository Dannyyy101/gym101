import SwiftUI

/// One day of the week strip: weekday, day number, and a mark for its state. A filled dot marks a
/// completed training, a ring a planned one; rest days have none. The selected day is filled and
/// today has a border.
struct StripDayCell: View {
    let day: CalendarDay
    let state: DayActivities.State
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(day.localDate.formatted(.dateTime.weekday(.narrow)))
                    .font(AppFont.caption2Strong)
                    .foregroundStyle(isSelected ? AppColor.onAccent : AppColor.textMuted)
                Text("\(day.day)")
                    .font(AppFont.bodyStrong.monospacedDigit())
                    .foregroundStyle(isSelected ? AppColor.onAccent : AppColor.text)
                mark
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? AppColor.accent : AppColor.surface, in: shape)
            .overlay(shape.stroke(day == .today ? AppColor.accent : .clear, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
    }

    private var mark: some View {
        Circle()
            .fill(state == .completed ? markColor : .clear)
            .stroke(state == .planned ? markColor : .clear, lineWidth: 1.5)
            .frame(width: 6, height: 6)
    }

    private var markColor: Color {
        isSelected ? AppColor.onAccent : AppColor.accent
    }

    private var accessibilityText: String {
        let date = day.localDate.formatted(.dateTime.weekday(.wide).day().month(.wide))
        return switch state {
        case .completed: "\(date), training completed"
        case .planned: "\(date), training planned"
        case .rest: "\(date), rest day"
        }
    }
}
