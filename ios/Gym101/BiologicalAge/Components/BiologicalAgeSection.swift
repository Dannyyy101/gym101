import SwiftData
import SwiftUI

/// The biological age on the Health page, from Apple Health and the strength workouts in the app
/// (decision 0086).
struct BiologicalAgeSection: View {
    let values: BiologicalAgeValues?
    @Query(filter: WorkoutRecord.visible) private var workouts: [WorkoutRecord]

    var body: some View {
        BiologicalAgeCard(result: values.map { BiologicalAgeCalculator.result(for: $0, strengthMinutes: strengthMinutes) })
    }

    private var strengthMinutes: Double {
        StrengthTrainingTime.weeklyMinutes(
            of: workouts.map { DateInterval(start: $0.startedAt, end: max($0.startedAt, $0.endedAt)) }, before: .now
        )
    }
}
