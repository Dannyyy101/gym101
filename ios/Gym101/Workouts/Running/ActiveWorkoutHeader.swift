import SwiftUI

/// The top of the running workout: the time since it started, the workout's name, "Finish",
/// and a "⋯" menu with "Discard Workout".
struct ActiveWorkoutHeader: View {
    let name: String
    let startedAt: Date
    let onFinish: () -> Void
    let onDiscard: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                TimelineView(.periodic(from: startedAt, by: 1)) { context in
                    Text(ElapsedTimeFormat.format(from: startedAt, to: context.date))
                        .font(AppFont.displayLarge)
                        .monospacedDigit()
                        .foregroundStyle(AppColor.text)
                }
                Text(name)
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.textMuted)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            finishButton
            menu
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 16)
    }

    private var finishButton: some View {
        Button(action: onFinish) {
            Text("Finish")
                .font(AppFont.headline)
                .foregroundStyle(AppColor.accent)
                .padding(.horizontal, 22)
                .frame(height: 44)
                .background(AppColor.accent.opacity(0.18), in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private var menu: some View {
        Menu {
            Button("Discard Workout", systemImage: "trash", role: .destructive, action: onDiscard)
        } label: {
            Image(systemName: "ellipsis")
                .font(AppFont.icon)
                .foregroundStyle(AppColor.text)
                .frame(width: 44, height: 44)
                .background(AppColor.surface, in: Circle())
        }
        .accessibilityLabel("More")
    }
}
