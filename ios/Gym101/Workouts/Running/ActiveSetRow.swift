import SwiftUI

/// One set of the running workout: its number, a cell per value (tap to change), and the
/// button that checks it off. Tapping that button also hides the keyboard. Swiping it to the left deletes the set (decision 0088).
struct ActiveSetRow: View {
    let number: Int
    @Binding var set: ActiveSetValue
    let columns: [SetColumn]
    /// Called when the set is checked off, not when it is unchecked.
    let onCompleted: () -> Void
    /// Deletes the set, with all its sides.
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: SetTableLayout.spacing) {
            SetDeletionMenu(onDelete: onDelete) {
                SetNumberBadge(number: number, side: set.values.side)
            }
            ForEach(columns, id: \.self) { column in
                cell(for: column)
            }
            SetCheckButton(isCompleted: set.isCompleted, action: checkButtonTapped)
        }
        .completedSetRow(set.isCompleted)
        .swipeToDeleteSet(onDelete)
    }

    @ViewBuilder
    private func cell(for column: SetColumn) -> some View {
        switch column {
        case .weight: SetValueField(value: $set.values.weightKg, unit: column.unit)
        case .reps: SetValueField(value: $set.values.reps, unit: column.unit)
        case .duration: SetValueField(value: $set.values.durationSeconds, unit: column.unit)
        case .distance: SetValueField(value: $set.values.distanceMeters, unit: column.unit)
        case .rest: EmptyView()
        }
    }

    private func checkButtonTapped() {
        dismissKeyboard()
        toggle()
    }

    private func toggle() {
        set.isCompleted.toggle()
        if set.isCompleted {
            onCompleted()
        }
    }
}
