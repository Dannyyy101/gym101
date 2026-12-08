import SwiftUI

/// An exercise of the running workout: header, its sets with the rest time between them, and
/// "Add Set", which copies the last set.
struct ActiveExerciseCard: View {
    @Binding var entry: ActiveExerciseValue
    let name: String
    /// `nil` if the exercise was deleted.
    let exercise: ExerciseRecord?
    /// Called with the set's rest time when a set is checked off.
    let onSetCompleted: (_ restSeconds: Int?) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ExerciseCardHeader(name: name, exercise: exercise, setCount: entry.sets.count)
            VStack(spacing: SetTableLayout.spacing) {
                SetTableHeader(columns: columns)
                    .padding(.trailing, SetTableLayout.numberWidth + SetTableLayout.spacing)
                ForEach($entry.sets) { $set in
                    ActiveSetRow(
                        number: number(of: set.id),
                        set: $set,
                        columns: columns,
                        onCompleted: { onSetCompleted(set.values.restSeconds) }
                    )
                    if let rest = set.values.restSeconds {
                        RestDivider(seconds: rest)
                    }
                }
            }
            addSetButton
        }
        .card()
    }

    /// The value columns of the exercise's tracking type. The rest sits between the rows.
    private var columns: [SetColumn] {
        SetColumn.values(for: exercise?.trackingTypeValue ?? "")
    }

    private var addSetButton: some View {
        Button {
            entry.addSet()
        } label: {
            Label("Add Set", systemImage: "plus")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.accent)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// The set's number, counted from 1.
    private func number(of id: UUID) -> Int {
        (entry.sets.firstIndex { $0.id == id } ?? 0) + 1
    }
}
