import SwiftUI

/// Today's strain: the score, the minutes in each heart rate zone, the workouts and active
/// energy, and the last 7 days (decision 0039).
struct StrainPage: View {
    @Environment(HealthSummaryModel.self) private var model

    var body: some View {
        ScrollView {
            if let today = model.today, today.strain.hasHeartRates {
                content(today)
            }
        }
        .scrollIndicators(.hidden)
        .pageBackground()
        .navigationTitle("Strain")
        .navigationBarTitleDisplayMode(.large)
        .overlay {
            if model.hasLoaded && model.today?.strain.hasHeartRates != true {
                ContentUnavailableView(
                    "No Heart Rate Data", systemImage: "heart",
                    description: Text("Strain is computed from the heart rate Apple Watch records.")
                )
            }
        }
    }

    private func content(_ today: DaySummary) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ScoreHeader(
                value: today.strain.score.formatted(.number.precision(.fractionLength(1))),
                unit: "of 21",
                progress: today.strain.progress,
                color: AppColor.accent,
                caption: "How hard your body worked today, from the time your heart rate spent in each zone."
            )
            zonesCard(today.strain)
            activityCard(today)
            weekCard
        }
        .padding(.vertical, 8)
    }

    private func zonesCard(_ strain: Strain) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel("Heart Rate Zones")
            HeartRateZoneBars(zoneMinutes: strain.zoneMinutes)
        }
        .card()
    }

    private func activityCard(_ today: DaySummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Activity")
            StatRow(label: "Active Energy", value: today.activeEnergy.map { "\(Int($0.rounded())) kcal" } ?? "–")
            ForEach(today.workouts) { workout in
                RowDivider()
                WorkoutRow(workout: workout)
            }
        }
        .card()
    }

    private var weekCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel("Last 7 Days")
            WeekChart(
                bars: model.summaries.map {
                    .init(day: $0.day, value: $0.strain.hasHeartRates ? $0.strain.score : nil, color: AppColor.accent)
                },
                maximum: Strain.maxScore
            )
        }
        .card()
    }
}
