import SwiftUI

/// A line after a set with its rest time in the middle, e.g. "01:30" or "No Rest". Tapping it
/// opens a dropdown of rest times.
struct EditableRestDivider: View {
    @Binding var seconds: Int?

    var body: some View {
        HStack(spacing: 8) {
            RowDivider()
            menu
            RowDivider()
        }
    }

    private var menu: some View {
        Menu {
            Picker("Rest", selection: $seconds) {
                ForEach(RestTime.options(including: seconds), id: \.self) { option in
                    Text(RestTime.displayName(of: option)).tag(option)
                }
            }
        } label: {
            Pill(RestTime.displayName(of: seconds))
                .monospacedDigit()
                .fixedSize()
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Rest: \(RestTime.displayName(of: seconds))")
    }
}
