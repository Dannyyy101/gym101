import SwiftData
import SwiftUI

/// The running workout while its sheet is closed, shown above the tab bar: its name and the time
/// since it started. Tapping it opens the workout again, like the mini player in Apple Music
/// (decision 0066). Takes no space while no workout runs.
struct MinimizedWorkoutBar: View {
    let onExpand: () -> Void
    @Query private var activeWorkouts: [ActiveWorkoutRecord]

    var body: some View {
        if let workout = activeWorkouts.first {
            Button(action: onExpand) {
                label(for: workout)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .accessibilityHint("Opens the running workout")
        }
    }

    private func label(for workout: ActiveWorkoutRecord) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "dumbbell.fill")
                .font(AppFont.iconMedium)
                .foregroundStyle(AppColor.accent)
            Text(workout.name)
                .font(AppFont.bodyStrong)
                .foregroundStyle(AppColor.text)
                .lineLimit(1)
            Spacer(minLength: 0)
            elapsedTime(since: workout.startedAt)
            Image(systemName: "chevron.up")
                .font(AppFont.bodyStrong)
                .foregroundStyle(AppColor.textMuted)
        }
        .padding(.horizontal, 18)
        .frame(height: 52)
        .background(AppColor.surface, in: Capsule())
        .contentShape(Capsule())
    }

    private func elapsedTime(since start: Date) -> some View {
        TimelineView(.periodic(from: start, by: 1)) { context in
            Text(ElapsedTimeFormat.format(from: start, to: context.date))
                .font(AppFont.headline)
                .monospacedDigit()
                .foregroundStyle(AppColor.text)
        }
    }
}
