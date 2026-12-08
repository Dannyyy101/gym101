import SwiftUI

/// One set row in the set table, read-only: its number and one cell per column. The rest only
/// shows on the last row of a set.
struct SetTableRow: View {
    let number: Int
    let set: TemplateSetValue
    let columns: [SetColumn]
    let showsRest: Bool

    var body: some View {
        HStack(spacing: SetTableLayout.spacing) {
            SetNumberBadge(number: number, side: set.side)
            ForEach(columns, id: \.self) { column in
                if column == .rest && !showsRest {
                    EmptySetCell()
                } else {
                    SetCellText(value: column.displayValue(of: set), unit: column.unit)
                        .setCell()
                }
            }
        }
    }
}
