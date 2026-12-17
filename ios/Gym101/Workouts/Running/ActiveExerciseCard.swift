import SwiftUI

/// An exercise of the running workout: header, its sets with the rest time between them,
/// "Progress", and "Add Set", which copies the last set (of every side). The rest follows the last row of a set
/// and its timer starts once every row of the set is checked off. An exercise added during the
/// workout can be removed and its rest times changed (decision 0084).
struct ActiveExerciseCard: View {
    @Binding var entry: ActiveExerciseValue
    let name: String
    /// `nil` if the exercise was deleted.
    let exercise: ExerciseRecord?
    /// Called with the set's rest time when the last unchecked row of a set is checked off.
    let onSetCompleted: (_ restSeconds: Int?) -> Void
    /// Removes the exercise from the workout.
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ExerciseCardHeader(name: name, exercise: exercise, setCount: entry.setCount) {
                if isAdded {
                    removeMenu
                }
            }
            VStack(spacing: SetTableLayout.spacing) {
                SetTableHeader(columns: columns)
                    .padding(.trailing, SetTableLayout.numberWidth + SetTableLayout.spacing)
                ForEach($entry.sets) { $set in
                    ActiveSetRow(
                        number: number(of: set.id),
                        set: $set,
                        columns: columns,
                        onCompleted: { rowCompleted(set.id) }
                    )
                    if isLastRowOfSet(set.id) {
                        restDivider($set.values.restSeconds)
                    }
                }
            }
            footer
        }
        .card()
        .completedExerciseCard(entry.isCompleted)
    }

    /// The value columns of the exercise's tracking type. The rest sits between the rows.
    private var columns: [SetColumn] {
        SetColumn.values(for: exercise?.trackingTypeValue ?? "")
    }

    private var isAdded: Bool {
        entry.isAdded ?? false
    }

    /// The rest after a set. For a template's exercise it only shows if the set has one.
    @ViewBuilder
    private func restDivider(_ seconds: Binding<Int?>) -> some View {
        if isAdded {
            EditableRestDivider(seconds: seconds)
        } else if let rest = seconds.wrappedValue {
            RestDivider(seconds: rest)
        }
    }

    private var removeMenu: some View {
        Menu {
            Button("Remove Exercise", systemImage: "trash", role: .destructive, action: onRemove)
        } label: {
            Image(systemName: "ellipsis")
                .font(AppFont.icon)
                .foregroundStyle(AppColor.textMuted)
                .frame(width: 36, height: 36)
                .background(AppColor.line, in: Circle())
        }
        .accessibilityLabel("More for \(name)")
    }

    private var footer: some View {
        HStack(spacing: 0) {
            ProgressButton(exerciseID: entry.exerciseID, name: name, exercise: exercise)
            Rectangle()
                .fill(AppColor.line)
                .frame(width: 1, height: 24)
            addSetButton
        }
    }

    private var addSetButton: some View {
        Button {
            entry.addSet()
        } label: {
            Label("Add Set", systemImage: "plus")
                .font(AppFont.bodyStrong)
                .foregroundStyle(AppColor.accent)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// The number of the set the row belongs to, counted from 1.
    private func number(of id: UUID) -> Int {
        SetNumbering.number(at: index(of: id), sides: entry.sides)
    }

    private func isLastRowOfSet(_ id: UUID) -> Bool {
        SetNumbering.isLastRowOfSet(at: index(of: id), sides: entry.sides)
    }

    private func index(of id: UUID) -> Int {
        entry.sets.firstIndex { $0.id == id } ?? 0
    }

    /// Starts the set's rest once every row of the set is checked off.
    private func rowCompleted(_ id: UUID) {
        let rows = SetNumbering.indicesOfSet(containing: index(of: id), sides: entry.sides)
        guard rows.allSatisfy({ entry.sets[$0].isCompleted }), let last = rows.last else { return }
        onSetCompleted(entry.sets[last].values.restSeconds)
    }
}
