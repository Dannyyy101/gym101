import SwiftUI

/// The latest workouts of one sport, newest first, with "See All" when there are more.
struct RecentEnduranceSection: View {
    private static let shownCount = 3

    let sport: EnduranceSport
    /// All workouts of the sport, newest first.
    let workouts: [EnduranceWorkout]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            if workouts.isEmpty {
                emptyCard
            } else {
                EnduranceWorkoutList(workouts: Array(workouts.prefix(Self.shownCount)))
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Recent")
                .font(AppFont.displayMedium)
                .foregroundStyle(AppColor.text)
            Spacer()
            if workouts.count > Self.shownCount {
                NavigationLink("See All", value: EnduranceHistoryRoute(sport: sport))
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.textMuted)
            }
        }
    }

    private var emptyCard: some View {
        Text("No \(sport.pluralName) Yet")
            .font(AppFont.headline)
            .foregroundStyle(AppColor.textMuted)
            .card()
    }
}
