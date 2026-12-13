import SwiftUI

/// "This Week" of one sport: the distance, a bar per day, and the number of workouts, their time
/// and the average pace or speed.
struct EnduranceWeekCard: View {
    private static let barAreaHeight: CGFloat = 92
    private static let emptyBarHeight: CGFloat = 6

    let sport: EnduranceSport
    let week: EnduranceWeek

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("This Week")
                .font(AppFont.displayMedium)
                .foregroundStyle(AppColor.text)
            VStack(alignment: .leading, spacing: 16) {
                distance
                bars
                RowDivider()
                stats
            }
            .card()
        }
    }

    private var distance: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(EnduranceFormat.distanceValue(week.distanceInMeters, of: sport))
                .font(AppFont.displayLarge.monospacedDigit())
                .foregroundStyle(AppColor.text)
            Text(EnduranceFormat.distanceUnit(of: sport))
                .font(AppFont.headline)
                .foregroundStyle(AppColor.textMuted)
        }
        .accessibilityElement(children: .combine)
    }

    private var bars: some View {
        let longest = week.days.map(week.distanceInMeters(on:)).max() ?? 0
        return HStack(alignment: .bottom, spacing: 10) {
            ForEach(week.days, id: \.self) { day in
                bar(on: day, longest: longest)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Distance per day")
        .accessibilityValue(barsDescription)
    }

    private func bar(on day: CalendarDay, longest: Double) -> some View {
        let distance = week.distanceInMeters(on: day)
        let height = longest > 0 && distance > 0
            ? max(Self.emptyBarHeight, Self.barAreaHeight * distance / longest)
            : Self.emptyBarHeight
        return VStack(spacing: 6) {
            Spacer(minLength: 0)
            RoundedRectangle(cornerRadius: distance > 0 ? 6 : 3, style: .continuous)
                .fill(distance > 0 ? AppColor.accent : AppColor.line)
                .frame(height: height)
            Text(day.localDate.formatted(.dateTime.weekday(.narrow)))
                .font(day == .today ? AppFont.caption2Strong : AppFont.caption2)
                .foregroundStyle(day == .today ? AppColor.text : AppColor.textMuted)
        }
        .frame(maxWidth: .infinity)
        .frame(height: Self.barAreaHeight + 20)
    }

    private var barsDescription: String {
        week.days.compactMap { day in
            let distance = week.distanceInMeters(on: day)
            guard distance > 0 else { return nil }
            let weekday = day.localDate.formatted(.dateTime.weekday(.wide))
            return "\(weekday) \(EnduranceFormat.distance(distance, of: sport))"
        }
        .joined(separator: ", ")
    }

    private var stats: some View {
        HStack(alignment: .top, spacing: 8) {
            stat(sport.pluralName, value: "\(week.workouts.count)")
            stat("Time", value: EnduranceFormat.duration(week.duration))
            stat(sport.averageTitle, value: average)
        }
    }

    private var average: String {
        guard let measured = week.measured else { return "–" }
        return EnduranceFormat.average(
            duration: measured.duration, distanceInMeters: measured.distanceInMeters, of: sport
        )
    }

    private func stat(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textMuted)
            Text(value)
                .font(AppFont.headline.monospacedDigit())
                .foregroundStyle(AppColor.text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
