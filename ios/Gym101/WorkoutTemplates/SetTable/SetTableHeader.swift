import SwiftUI

/// The column titles of the set table: "Set", then one title per value column.
struct SetTableHeader: View {
    let columns: [SetColumn]

    var body: some View {
        HStack(spacing: SetTableLayout.spacing) {
            SectionLabel("Set")
                .frame(width: SetTableLayout.numberWidth)
            ForEach(columns, id: \.self) { column in
                SectionLabel(column.title)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}
