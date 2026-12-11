import SwiftUI

/// Tints a set row green once it is checked off (decision 0067).
private struct CompletedSetRowModifier: ViewModifier {
    let isCompleted: Bool
    /// How far the tint reaches beyond the row, without moving it.
    private let outset: CGFloat = 4

    func body(content: Content) -> some View {
        content.background {
            if isCompleted {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(AppColor.completed.opacity(0.35))
                    .padding(-outset)
            }
        }
    }
}

/// Tints an exercise card green once all its sets are checked off (decision 0067).
private struct CompletedExerciseCardModifier: ViewModifier {
    let isCompleted: Bool

    func body(content: Content) -> some View {
        content.overlay {
            if isCompleted {
                shape
                    .fill(AppColor.completed.opacity(0.1))
                    .stroke(AppColor.completed, lineWidth: 2)
                    .allowsHitTesting(false)
            }
        }
    }

    /// The shape of `card()`.
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
    }
}

extension View {
    func completedSetRow(_ isCompleted: Bool) -> some View {
        modifier(CompletedSetRowModifier(isCompleted: isCompleted))
    }

    func completedExerciseCard(_ isCompleted: Bool) -> some View {
        modifier(CompletedExerciseCardModifier(isCompleted: isCompleted))
    }
}
