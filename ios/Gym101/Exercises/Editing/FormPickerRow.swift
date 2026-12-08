import SwiftUI

/// A form row with a title and a dropdown on the right.
struct FormPickerRow<Value: Hashable, Options: View>: View {
    let title: String
    @Binding var selection: Value
    @ViewBuilder let options: () -> Options

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 15))
                .foregroundStyle(AppColor.text)
            Spacer()
            Picker(title, selection: $selection, content: options)
                .pickerStyle(.menu)
                .labelsHidden()
                .fixedSize()
                .tint(AppColor.textMuted)
        }
    }
}
