import SwiftUI

/// Today's recovery: the score, the values it comes from compared to their baselines, and the
/// last 7 days (decision 0039).
struct RecoveryPage: View {
    @Environment(HealthSummaryModel.self) private var model

    var body: some View {
        ScrollView {
            if let recovery = model.today?.recovery {
                content(recovery)
            }
        }
        .scrollIndicators(.hidden)
        .pageBackground()
        .navigationTitle("Recovery")
        .navigationBarTitleDisplayMode(.large)
        .overlay {
            if model.hasLoaded && model.today?.recovery == nil {
                ContentUnavailableView(
                    "Not Enough Data", systemImage: "heart.text.square",
                    description: Text(
                        "Recovery needs the heart rate variability Apple Watch records at night, from last night and at least 4 nights before."
                    )
                )
            }
        }
    }

    private func content(_ recovery: Recovery) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ScoreHeader(
                value: "\(recovery.score)%",
                unit: "recovered",
                progress: recovery.progress,
                color: recovery.level.color,
                caption: recovery.level.advice
            )
            contributorsCard(recovery)
            weekCard
        }
        .padding(.vertical, 8)
    }

    private func contributorsCard(_ recovery: Recovery) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Based On")
            StatRow(
                label: "Heart Rate Variability",
                value: "\(Int(recovery.heartRateVariability.rounded())) ms",
                detail: "30-day average \(Int(recovery.heartRateVariabilityBaseline.rounded())) ms"
            )
            RowDivider()
            StatRow(
                label: "Resting Heart Rate",
                value: recovery.restingHeartRate.map { "\(Int($0.rounded())) bpm" } ?? "–",
                detail: recovery.restingHeartRateBaseline.map { "30-day average \(Int($0.rounded())) bpm" }
            )
            RowDivider()
            StatRow(
                label: "Sleep",
                value: recovery.sleepPerformance.map { "\(Int(($0 * 100).rounded()))%" } ?? "–",
                detail: "of 8 hours"
            )
        }
        .card()
    }

    private var weekCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel("Last 7 Days")
            WeekChart(
                bars: model.summaries.map { summary in
                    .init(
                        day: summary.day,
                        value: summary.recovery.map { Double($0.score) },
                        color: summary.recovery?.level.color ?? AppColor.line
                    )
                },
                maximum: 100
            )
        }
        .card()
    }
}
