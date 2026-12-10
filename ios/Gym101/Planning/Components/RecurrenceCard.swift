import SwiftUI

/// The repeat settings, with the options of the Apple Calendar app.
struct RecurrenceCard: View {
    @Binding var draft: RecurrenceDraft
    let start: CalendarDay

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            FormPickerRow(title: "Repeat", selection: $draft.frequency) {
                Text("Never").tag(TrainingRecurrence.Frequency?.none)
                ForEach(TrainingRecurrence.Frequency.allCases, id: \.self) { frequency in
                    Text(frequency.title).tag(TrainingRecurrence.Frequency?.some(frequency))
                }
            }
            if let frequency = draft.frequency {
                RowDivider()
                intervalRow(frequency)
                options(frequency)
                RowDivider()
                endRows
            }
        }
        .card()
    }

    private func intervalRow(_ frequency: TrainingRecurrence.Frequency) -> some View {
        Stepper(value: $draft.interval, in: 1...999) {
            Text(draft.interval == 1
                ? "Every \(frequency.unitName)"
                : "Every \(draft.interval) \(frequency.unitName)s")
                .font(AppFont.body)
                .foregroundStyle(AppColor.text)
        }
    }

    @ViewBuilder
    private func options(_ frequency: TrainingRecurrence.Frequency) -> some View {
        switch frequency {
        case .daily:
            EmptyView()
        case .weekly:
            SelectionGrid(
                values: 1...7, columns: 7, title: RecurrenceSummary.weekdayName,
                selection: $draft.weekdays, fallback: start.weekday
            )
        case .monthly:
            ordinalToggle
            if draft.usesOrdinal {
                ordinalRows
            } else {
                SelectionGrid(
                    values: 1...31, columns: 7, title: String.init,
                    selection: $draft.daysOfMonth, fallback: start.day
                )
            }
        case .yearly:
            SelectionGrid(
                values: 1...12, columns: 4, title: RecurrenceSummary.monthName,
                selection: $draft.months, fallback: start.month
            )
            ordinalToggle
            if draft.usesOrdinal {
                ordinalRows
            }
        }
    }

    private var ordinalToggle: some View {
        Toggle("On a Weekday", isOn: $draft.usesOrdinal)
            .font(AppFont.body)
            .foregroundStyle(AppColor.text)
            .tint(AppColor.recoveryHigh)
    }

    @ViewBuilder
    private var ordinalRows: some View {
        FormPickerRow(title: "On the", selection: $draft.ordinal.position) {
            ForEach(TrainingRecurrence.Position.allCases, id: \.self) { Text($0.title).tag($0) }
        }
        FormPickerRow(title: "Day", selection: $draft.ordinal.day) {
            ForEach(TrainingRecurrence.DayKind.allCases, id: \.self) { Text($0.title).tag($0) }
        }
    }

    @ViewBuilder
    private var endRows: some View {
        Toggle("End Repeat", isOn: $draft.hasEnd)
            .font(AppFont.body)
            .foregroundStyle(AppColor.text)
            .tint(AppColor.recoveryHigh)
        if draft.hasEnd {
            DatePicker("On Date", selection: $draft.end, in: start.localDate..., displayedComponents: .date)
                .font(AppFont.body)
                .foregroundStyle(AppColor.text)
        }
    }
}
