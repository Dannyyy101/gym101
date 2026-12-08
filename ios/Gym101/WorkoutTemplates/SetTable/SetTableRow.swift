import SwiftUI

/// One set in the set table, read-only: its number and one cell per column.
struct SetTableRow: View {
    let number: Int
    let set: TemplateSetValue
    let columns: [SetColumn]

    var body: some View {
        HStack(spacing: SetTableLayout.spacing) {
            SetNumberBadge(number: number)
            ForEach(columns, id: \.self) { column in
                SetCellText(value: column.displayValue(of: set), unit: column.unit)
                    .setCell()
            }
        }
    }
}
