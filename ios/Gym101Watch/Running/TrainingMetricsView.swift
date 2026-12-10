import SwiftUI

/// The time since the training started, its name, and the heart rate and energy the workout
/// session measures.
struct TrainingMetricsView: View {
    let training: RunningTraining
    @Environment(WorkoutSession.self) private var workoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            TimelineView(.periodic(from: training.startedAt, by: 1)) { context in
                Text(ElapsedTimeFormat.format(from: training.startedAt, to: context.date))
                    .font(.system(.title, design: .rounded).weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(.yellow)
            }
            Text(training.name)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            HStack(spacing: 12) {
                metric(workoutSession.heartRate, unit: "BPM", systemImage: "heart.fill", tint: .red)
                metric(workoutSession.activeEnergy, unit: "kcal", systemImage: "flame.fill", tint: .orange)
            }
            .font(.body.monospacedDigit())
        }
        .listRowBackground(Color.clear)
    }

    private func metric(_ value: Double?, unit: String, systemImage: String, tint: Color) -> some View {
        Label {
            Text(value.map { "\(Int($0.rounded())) \(unit)" } ?? "-- \(unit)")
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(tint)
        }
    }
}
