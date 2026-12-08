import SwiftUI

/// An exercise of a template on the detail page: header, then its sets as a table. The rest
/// column only shows if a set has a rest time.
struct TemplateExerciseCard: View {
    let entry: TemplateExerciseValue
    let name: String
    /// `nil` if the exercise was deleted.
    let exercise: ExerciseRecord?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ExerciseCardHeader(name: name, exercise: exercise, setCount: entry.sets.count)
            VStack(spacing: SetTableLayout.spacing) {
                SetTableHeader(columns: columns)
                ForEach(Array(entry.sets.enumerated()), id: \.offset) { index, set in
                    SetTableRow(number: index + 1, set: set, columns: columns)
                }
            }
        }
        .card()
    }

    private var columns: [SetColumn] {
        let hasRest = entry.sets.contains { $0.restSeconds != nil }
        return SetColumn.values(for: exercise?.trackingTypeValue ?? "") + (hasRest ? [.rest] : [])
    }
}
