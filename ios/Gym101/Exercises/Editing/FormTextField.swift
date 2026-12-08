import SwiftUI

/// Borderless text field for forms inside cards.
struct FormTextField: View {
    let placeholder: String
    @Binding var text: String
    var isMultiline = false

    var body: some View {
        TextField(
            "",
            text: $text,
            prompt: Text(placeholder).foregroundStyle(AppColor.textMuted),
            axis: isMultiline ? .vertical : .horizontal
        )
        .font(.system(size: 15))
        .foregroundStyle(AppColor.text)
        .lineLimit(isMultiline ? 3...8 : 1...1)
    }
}
