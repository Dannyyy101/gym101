import SwiftUI

/// An exercise of a template in the form: header with a menu to remove the exercise, its sets
/// as an editable table, and "Add Set", which copies the last set (of every side).
struct EditableTemplateExerciseCard: View {
    @Binding var entry: TemplateExerciseDraft
    let name: String
    /// `nil` if the exercise was deleted.
    let exercise: ExerciseRecord?
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ExerciseCardHeader(name: name, exercise: exercise, setCount: entry.setCount) {
                removeMenu
            }
            VStack(spacing: SetTableLayout.spacing) {
                SetTableHeader(columns: columns)
                ForEach($entry.sets) { $set in
                    EditableSetRow(
                        number: number(of: set.id),
                        set: $set.value,
                        columns: columns,
                        showsRest: isLastRowOfSet(set.id),
                        canDelete: entry.setCount > 1,
                        onDelete: { entry.deleteSet(containing: set.id) }
                    )
                }
            }
            addSetButton
        }
        .card()
    }

    /// Value columns of the exercise's tracking type, and always the rest, so it can be set.
    private var columns: [SetColumn] {
        SetColumn.values(for: exercise?.trackingTypeValue ?? "") + [.rest]
    }

    private var removeMenu: some View {
        Menu {
            Button("Remove Exercise", systemImage: "trash", role: .destructive, action: onRemove)
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AppColor.textMuted)
                .frame(width: 36, height: 36)
                .background(AppColor.line, in: Circle())
        }
        .accessibilityLabel("More for \(name)")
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
}
