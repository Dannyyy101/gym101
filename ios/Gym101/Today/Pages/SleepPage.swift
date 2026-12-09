import SwiftUI

/// Last night's sleep: time asleep against the sleep need, bedtime and wake-up, the stages, and
/// the last 7 nights (decision 0039).
struct SleepPage: View {
    @Environment(HealthSummaryModel.self) private var model

    var body: some View {
        ScrollView {
            if let night = model.today?.night {
                content(night)
            }
        }
        .scrollIndicators(.hidden)
        .pageBackground()
        .navigationTitle("Sleep")
        .navigationBarTitleDisplayMode(.large)
        .overlay {
            if model.hasLoaded && model.today?.night == nil {
                ContentUnavailableView(
                    "No Sleep Data", systemImage: "bed.double",
                    description: Text("Sleep comes from Apple Health, e.g. from Apple Watch with sleep tracking on.")
                )
            }
        }
    }

    private func content(_ night: Night) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ScoreHeader(
                value: "\(night.score)%",
                unit: "sleep score",
                progress: Double(night.score) / 100,
                color: AppColor.accentSecondary,
                caption: "\(TimeFormat.words(night.asleepDuration)) asleep of the 8 hours your body needs."
            )
            timesCard(night)
            if night.hasStages {
                stagesCard(night)
            }
            weekCard
        }
        .padding(.vertical, 8)
    }

    private func timesCard(_ night: Night) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Last Night")
            StatRow(label: "Time Asleep", value: TimeFormat.words(night.asleepDuration))
            RowDivider()
            StatRow(label: "Bedtime", value: TimeFormat.time(night.interval.start))
            RowDivider()
            StatRow(label: "Wake-Up", value: TimeFormat.time(night.interval.end))
            RowDivider()
            StatRow(label: "Time in Bed", value: TimeFormat.words(night.interval.duration))
        }
        .card()
    }

    private func stagesCard(_ night: Night) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("Stages")
            SleepTimeline(night: night)
            ForEach(SleepStage.shown, id: \.self) { stage in
                RowDivider()
                HStack(spacing: 10) {
                    Circle()
                        .fill(stage.color)
                        .frame(width: 10, height: 10)
                    StatRow(label: stage.name, value: TimeFormat.words(night.duration(of: stage)))
                }
            }
        }
        .card()
    }

    private var weekCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel("Last 7 Nights (Hours)")
            WeekChart(
                bars: model.summaries.map {
                    .init(day: $0.day, value: $0.night.map { $0.asleepDuration / 3600 }, color: AppColor.accentSecondary)
                },
                maximum: max(10, (model.summaries.compactMap { $0.night?.asleepDuration }.max() ?? 0) / 3600)
            )
        }
        .card()
    }
}
