import SwiftUI

/// All workouts of one endurance sport, newest first, by month.
struct EnduranceHistoryPage: View {
    let sport: EnduranceSport
    @Environment(EnduranceWorkoutModel.self) private var model

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                ForEach(months, id: \.start) { month in
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel(month.start.formatted(.dateTime.month(.wide).year()))
                        EnduranceWorkoutList(workouts: month.workouts)
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .scrollIndicators(.hidden)
        .pageBackground()
        .navigationTitle(sport.pluralName)
        .navigationBarTitleDisplayMode(.large)
    }

    /// The workouts grouped by the month they started in, newest first.
    private var months: [(start: Date, workouts: [EnduranceWorkout])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: model.workouts(of: sport)) { workout in
            calendar.dateInterval(of: .month, for: workout.interval.start)?.start ?? workout.interval.start
        }
        return grouped
            .map { (start: $0.key, workouts: $0.value.sorted { $0.interval.start > $1.interval.start }) }
            .sorted { $0.start > $1.start }
    }
}
