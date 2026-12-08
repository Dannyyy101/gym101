import SwiftUI

/// A full-width row with centered red text for destructive actions, like "Delete Contact"
/// at the bottom of the edit screen in Apple's Contacts app.
struct DestructiveRowButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(role: .destructive, action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.destructive)
                .frame(maxWidth: .infinity)
                .card()
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
