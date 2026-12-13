import SwiftUI

/// Distance, time and average pace or speed of a run, ride or swim in the feed (decision 0082).
/// A sport this app doesn't know shows only the time.
struct FeedEnduranceStats: View {
    let endurance: Components.Schemas.WorkoutEndurance

    var body: some View {
        HStack(alignment: .top, spacing: 24) {
            if let sport = EnduranceWorkoutMapping.sport(of: endurance), let distance = endurance.distanceMeters, distance > 0 {
                stat("Distance", EnduranceFormat.distance(distance, of: sport))
                stat("Time", EnduranceFormat.duration(duration))
                stat(sport.averageTitle, EnduranceFormat.average(duration: duration, distanceInMeters: distance, of: sport))
            } else {
                stat("Time", EnduranceFormat.duration(duration))
            }
        }
    }

    private var duration: TimeInterval {
        TimeInterval(endurance.durationSeconds)
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionLabel(label)
            Text(value)
                .font(AppFont.displaySmall)
                .foregroundStyle(AppColor.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .combine)
    }
}
