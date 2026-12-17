import SwiftUI

/// The Training page of an endurance sport below the calendar: this week, where the workouts
/// start, and the recent ones.
struct EnduranceOverview: View {
    let sport: EnduranceSport
    /// All workouts of the sport, newest first.
    let workouts: [EnduranceWorkout]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            EnduranceWeekCard(sport: sport, week: EnduranceWeek(containing: .today, from: workouts))
            AppleWorkoutNote(sport: sport)
                .padding(.bottom, 14)
            RecentEnduranceSection(sport: sport, workouts: workouts)
        }
    }
}
