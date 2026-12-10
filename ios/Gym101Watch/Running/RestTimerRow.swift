import SwiftUI

/// The running rest timer: the time left and "Skip". It hides itself when the time is up.
struct RestTimerRow: View {
    let endsAt: Date
    let onSkip: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { context in
            let remaining = Int(endsAt.timeIntervalSince(context.date).rounded(.up))
            if remaining > 0 {
                row(remaining: remaining)
            }
        }
    }

    private func row(remaining: Int) -> some View {
        HStack {
            Label {
                Text(SetValueFormat.duration(remaining))
                    .monospacedDigit()
            } icon: {
                Image(systemName: "timer")
            }
            Spacer(minLength: 0)
            Button("Skip", action: onSkip)
                .buttonStyle(.bordered)
                .fixedSize()
        }
        .accessibilityElement(children: .combine)
    }
}
