import SwiftUI

/// Numbered values as toggles in a grid, for days of the month, months and weekdays.
struct SelectionGrid: View {
    let values: ClosedRange<Int>
    let columns: Int
    let title: (Int) -> String
    @Binding var selection: Set<Int>
    /// Shown as selected while nothing is: the value of the start date.
    let fallback: Int

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: columns), spacing: 4) {
            ForEach(values, id: \.self) { value in
                cell(value)
            }
        }
    }

    private var shown: Set<Int> {
        selection.isEmpty ? [fallback] : selection
    }

    private func cell(_ value: Int) -> some View {
        let isSelected = shown.contains(value)
        return Button {
            toggle(value)
        } label: {
            Text(title(value))
                .font(AppFont.subheadlineStrong)
                .foregroundStyle(isSelected ? AppColor.onAccent : AppColor.text)
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(isSelected ? AppColor.accent : AppColor.line, in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func toggle(_ value: Int) {
        var changed = shown
        changed.formSymmetricDifference([value])
        selection = changed
    }
}
