import SwiftUI

/// An exercise of a template on the detail page: header, its sets as a table, and "Progress".
/// The rest column only shows if a set has a rest time.
struct TemplateExerciseCard: View {
    let entry: TemplateExerciseValue
    let name: String
    /// `nil` if the exercise was deleted.
    let exercise: ExerciseRecord?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ExerciseCardHeader(name: name, exercise: exercise, setCount: SetNumbering.setCount(sides: sides))
            VStack(spacing: SetTableLayout.spacing) {
                SetTableHeader(columns: columns)
                ForEach(Array(entry.sets.enumerated()), id: \.offset) { index, set in
                    SetTableRow(
                        number: SetNumbering.number(at: index, sides: sides),
                        set: set,
                        columns: columns,
                        showsRest: SetNumbering.isLastRowOfSet(at: index, sides: sides)
                    )
                }
            }
            ProgressButton(exerciseID: entry.exerciseID, name: name, exercise: exercise)
        }
        .card()
    }

    private var sides: [String?] {
        entry.sets.map(\.side)
    }

    private var columns: [SetColumn] {
        let hasRest = entry.sets.contains { $0.restSeconds != nil }
        return SetColumn.values(for: exercise?.trackingTypeValue ?? "") + (hasRest ? [.rest] : [])
    }
}
