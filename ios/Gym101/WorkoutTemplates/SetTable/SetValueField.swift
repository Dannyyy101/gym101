import SwiftUI

/// An editable set cell for a number, e.g. "[ 12 reps ]". The value changes with every
/// keystroke, so a tap on "Done" right after typing keeps what was typed. Empty means no value.
/// Tapping anywhere in the cell starts editing.
struct SetValueField<Format: ParseableFormatStyle>: View where Format.FormatOutput == String {
    @Binding var value: Format.FormatInput?
    let format: Format
    let unit: String?
    let keyboard: UIKeyboardType
    @State private var text: String
    @FocusState private var isFocused: Bool

    init(value: Binding<Format.FormatInput?>, format: Format, unit: String?, keyboard: UIKeyboardType) {
        _value = value
        self.format = format
        self.unit = unit
        self.keyboard = keyboard
        _text = State(initialValue: value.wrappedValue.map(format.format) ?? "")
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            TextField("", text: $text, prompt: Text("–").foregroundStyle(AppColor.textMuted))
                .focused($isFocused)
                .keyboardType(keyboard)
                .multilineTextAlignment(.center)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AppColor.text)
                .fixedSize()
            if let unit {
                Text(unit)
                    .font(.system(size: 15))
                    .foregroundStyle(AppColor.textMuted)
            }
        }
        .setCell()
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isFocused ? AppColor.accent : .clear, lineWidth: 1.5)
        }
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
        .onChange(of: text) { _, newText in
            value = parse(newText)
        }
    }

    private func parse(_ text: String) -> Format.FormatInput? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? nil : try? format.parseStrategy.parse(trimmed)
    }
}

extension SetValueField where Format == IntegerFormatStyle<Int> {
    /// A cell for whole numbers, e.g. reps or seconds.
    init(value: Binding<Int?>, unit: String?) {
        self.init(value: value, format: .number.grouping(.never), unit: unit, keyboard: .numberPad)
    }
}

extension SetValueField where Format == FloatingPointFormatStyle<Double> {
    /// A cell for decimal numbers, e.g. kilograms or meters.
    init(value: Binding<Double?>, unit: String?) {
        self.init(value: value, format: .number.grouping(.never), unit: unit, keyboard: .decimalPad)
    }
}
