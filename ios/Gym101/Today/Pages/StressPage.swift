import SwiftUI

/// Today's stress: the gauge, the latest heart rate variability and heart rate, the day's
/// readings, the time in each level, and the last 7 days (decision 0044).
struct StressPage: View {
    @Environment(HealthSummaryModel.self) private var model

    var body: some View {
        ScrollView {
            if let today = model.today, let stress = today.stress {
                content(today, stress)
            }
        }
        .scrollIndicators(.hidden)
        .pageBackground()
        .navigationTitle("Stress")
        .navigationBarTitleDisplayMode(.large)
        .overlay {
            if model.hasLoaded && model.today?.stress == nil {
                ContentUnavailableView(
                    "Not Enough Data", systemImage: "waveform.path.ecg",
                    description: Text(
                        "Stress needs the heart rate Apple Watch records today and at least 4 earlier heart rate variability readings."
                    )
                )
            }
        }
    }

    private func content(_ today: DaySummary, _ stress: Stress) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            StressGauge(score: stress.current, levelTitle: stress.level.title)
                .frame(maxWidth: .infinity)
            latestValues(today, stress)
            chartCard(today, stress)
            levelRows(stress)
            trends
        }
        .padding(.vertical, 8)
    }

    private func latestValues(_ today: DaySummary, _ stress: Stress) -> some View {
        HStack(spacing: 8) {
            LatestValueCard(
                title: "Latest HRV", systemImage: "waveform.path.ecg",
                value: stress.latestVariability.map { "\(Int($0.value.rounded()))" } ?? "–", unit: "ms",
                updatedAt: stress.latestVariability?.date
            )
            LatestValueCard(
                title: "Latest HR", systemImage: "heart.fill",
                value: today.latestHeartRate.map { "\(Int($0.value.rounded()))" } ?? "–", unit: "bpm",
                updatedAt: today.latestHeartRate?.date
            )
        }
    }

    private func chartCard(_ today: DaySummary, _ stress: Stress) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel("Today")
            StressDayChart(readings: stress.readings, sleep: today.night?.interval, day: today.day)
        }
        .card()
    }

    private func levelRows(_ stress: Stress) -> some View {
        let durations = StressCalculator.durations(of: stress.readings, until: .now)
        let total = durations.values.reduce(0, +)
        return VStack(spacing: 8) {
            ForEach(Array(StressLevel.allCases.reversed()), id: \.self) { level in
                StressLevelRow(level: level, duration: durations[level] ?? 0, total: total)
            }
        }
    }

    private var trends: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("Trends")
                .padding(.horizontal, 4)
            trendCard("Stress Score", "gauge.medium") { $0.average }
            trendCard("Non-Activity Stress", "figure.stand") { $0.averageOutsideWorkouts }
            trendCard("Sleep Stress", "moon.zzz.fill") { $0.averageAsleep }
        }
    }

    private func trendCard(_ title: String, _ systemImage: String, _ score: (Stress) -> Int?) -> some View {
        StressTrendCard(
            title: title, systemImage: systemImage,
            score: model.today?.stress.flatMap(score),
            points: model.summaries.map { .init(day: $0.day, score: $0.stress.flatMap(score)) }
        )
    }
}
