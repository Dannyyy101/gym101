import SwiftData
import SwiftUI

/// The exercises of a planned training with their sets.
struct RoutineList: View {
    let entries: [TemplateExerciseValue]
    /// Without a predicate, like on the template page (decision 0028).
    @Query private var exercises: [ExerciseRecord]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Routine")
                .font(AppFont.displayMedium)
                .foregroundStyle(AppColor.text)
            ForEach(Array(entries.enumerated()), id: \.offset) { _, entry in
                TemplateExerciseCard(
                    entry: entry,
                    name: lookup.name(of: entry.exerciseID),
                    exercise: lookup.exercise(entry.exerciseID)
                )
            }
        }
    }

    private var lookup: ExerciseLookup {
        ExerciseLookup(exercises)
    }
}
