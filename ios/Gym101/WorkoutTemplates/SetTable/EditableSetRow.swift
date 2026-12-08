import SwiftUI

/// One set row in the set table, editable: tap a cell to change it. Tapping the set number
/// offers "Delete Set" (with all its sides), unless it is the exercise's only set. The rest can
/// only be set on the last row of a set: one rest after both sides.
struct EditableSetRow: View {
    let number: Int
    @Binding var set: TemplateSetValue
    let columns: [SetColumn]
    let showsRest: Bool
    let canDelete: Bool
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: SetTableLayout.spacing) {
            Menu {
                Button("Delete Set", systemImage: "trash", role: .destructive, action: onDelete)
            } label: {
                SetNumberBadge(number: number, side: set.side)
            }
            .disabled(!canDelete)
            ForEach(columns, id: \.self) { column in
                cell(for: column)
            }
        }
    }

    @ViewBuilder
    private func cell(for column: SetColumn) -> some View {
        switch column {
        case .weight: SetValueField(value: $set.weightKg, unit: column.unit)
        case .reps: SetValueField(value: $set.reps, unit: column.unit)
        case .duration: SetValueField(value: $set.durationSeconds, unit: column.unit)
        case .distance: SetValueField(value: $set.distanceMeters, unit: column.unit)
        case .rest:
            if showsRest {
                RestCell(seconds: $set.restSeconds)
            } else {
                EmptySetCell()
            }
        }
    }
}
