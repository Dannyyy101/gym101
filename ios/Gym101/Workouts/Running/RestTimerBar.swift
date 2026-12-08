import SwiftUI

/// The running rest timer at the bottom of the workout: the exercise, the time left, and
/// "Skip". It hides itself when the time is up.
struct RestTimerBar: View {
    let endsAt: Date
    let exerciseName: String
    let onSkip: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { context in
            let remaining = Int(endsAt.timeIntervalSince(context.date).rounded(.up))
            if remaining > 0 {
                bar(remaining: remaining)
            }
        }
    }

    private func bar(remaining: Int) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "timer")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(AppColor.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text(exerciseName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColor.text)
                    .lineLimit(1)
                Text(SetValueFormat.duration(remaining))
                    .font(.system(size: 22, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(AppColor.text)
            }
            Spacer(minLength: 0)
            Button("Skip", action: onSkip)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.text)
                .padding(.horizontal, 18)
                .frame(height: 40)
                .background(AppColor.line, in: Capsule())
                .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(AppColor.surface, in: Capsule())
        .overlay(Capsule().stroke(AppColor.line, lineWidth: 1))
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .accessibilityElement(children: .combine)
    }
}
