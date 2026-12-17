import SwiftUI

/// Deletes a set by swiping its row to the left: a short swipe shows the trash button, a full one
/// deletes right away (decision 0088). Before iOS 27 rows outside a list can't be swiped;
/// `SetDeletionMenu` is there instead.
private struct SwipeToDeleteSetModifier: ViewModifier {
    let onDelete: () -> Void

    func body(content: Content) -> some View {
        if #available(iOS 27, *) {
            content.swipeActions(edge: .trailing, allowsFullSwipe: true) {
                Button("Delete Set", systemImage: "trash", role: .destructive, action: onDelete)
                    .labelStyle(.iconOnly)
            }
        } else {
            content
        }
    }
}

/// Makes the rows inside swipeable and keeps at most one of them open.
private struct SwipeableSetsModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 27, *) {
            content.swipeActionsContainer()
        } else {
            content
        }
    }
}

/// The set number. Before iOS 27 tapping it offers "Delete Set", like in the template form.
struct SetDeletionMenu<Label: View>: View {
    let onDelete: () -> Void
    @ViewBuilder let label: Label

    var body: some View {
        if #available(iOS 27, *) {
            label
        } else {
            Menu {
                Button("Delete Set", systemImage: "trash", role: .destructive, action: onDelete)
            } label: {
                label
            }
        }
    }
}

extension View {
    func swipeToDeleteSet(_ onDelete: @escaping () -> Void) -> some View {
        modifier(SwipeToDeleteSetModifier(onDelete: onDelete))
    }

    /// Goes around the scroll view with the rows that use `swipeToDeleteSet`.
    func swipeableSets() -> some View {
        modifier(SwipeableSetsModifier())
    }
}
