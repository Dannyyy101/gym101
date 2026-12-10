import SwiftUI

/// "Finish" and "Discard" of the running training. Finishing asks first like on the iPhone if
/// sets aren't checked off; without a checked-off set it only offers discarding (decision 0031).
struct TrainingControlsView: View {
    let training: RunningTraining
    @Environment(TrainingStore.self) private var store
    @State private var isConfirmingFinish = false
    @State private var isConfirmingDiscard = false

    var body: some View {
        HStack(spacing: 16) {
            ControlButton(title: "Finish", systemImage: "xmark", tint: .red, action: requestFinish)
            ControlButton(title: "Discard", systemImage: "trash", tint: .gray) { isConfirmingDiscard = true }
        }
        .confirmationDialog(finishQuestion, isPresented: $isConfirmingFinish, titleVisibility: .visible) {
            finishActions
        }
        .confirmationDialog("Discard this workout?", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
            Button("Discard Workout", role: .destructive, action: store.discard)
        }
    }

    private var finishQuestion: String {
        if training.completedSetCount == 0 {
            return "No set is checked off yet."
        }
        let count = training.uncompletedSetCount
        return count == 1
            ? "1 set isn't checked off and won't be saved."
            : "\(count) sets aren't checked off and won't be saved."
    }

    @ViewBuilder
    private var finishActions: some View {
        if training.completedSetCount == 0 {
            Button("Discard Workout", role: .destructive, action: store.discard)
        } else {
            Button("Finish Workout", action: store.finish)
        }
    }

    /// Finishes right away if every set is checked off, otherwise asks first.
    private func requestFinish() {
        if training.uncompletedSetCount == 0 && training.completedSetCount > 0 {
            store.finish()
        } else {
            isConfirmingFinish = true
        }
    }
}

/// A round button with its title below, like the controls of Apple's Workout app.
private struct ControlButton: View {
    let title: String
    let systemImage: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Button(action: action) {
                Image(systemName: systemImage)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(tint)
                    .frame(width: 64, height: 64)
                    .background(tint.opacity(0.25), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(title)
            Text(title)
                .font(.footnote)
                .accessibilityHidden(true)
        }
    }
}
