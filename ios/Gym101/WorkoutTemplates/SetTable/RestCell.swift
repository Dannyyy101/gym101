import SwiftUI

/// An editable set cell for the rest after the set: shows "03:00" and opens a dropdown of rest
/// times.
struct RestCell: View {
    @Binding var seconds: Int?

    var body: some View {
        Menu {
            Picker("Rest", selection: $seconds) {
                ForEach(RestTime.options(including: seconds), id: \.self) { option in
                    Text(RestTime.displayName(of: option)).tag(option)
                }
            }
        } label: {
            SetCellText(value: seconds.map(SetValueFormat.duration), unit: nil)
                .setCell()
        }
        .accessibilityLabel("Rest: \(RestTime.displayName(of: seconds))")
    }
}
