import SwiftUI

/// Name, day, and a further line of a planned training.
struct PlannedTrainingHeader: View {
    let name: String
    let day: CalendarDay
    let detail: String

    var body: some View {
        VStack(spacing: 8) {
            Text(name)
                .font(AppFont.displayLarge)
                .foregroundStyle(AppColor.text)
                .multilineTextAlignment(.center)
            Text(day.localDate.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(AppFont.headline)
                .foregroundStyle(AppColor.text)
            Text(detail)
                .font(AppFont.subheadline)
                .foregroundStyle(AppColor.textMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}
