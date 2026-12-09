import SwiftUI

/// Recovery, strain, and sleep of today as three rings in a row (decision 0039). Each ring opens
/// its page.
struct TodayRingsCard: View {
    let today: DaySummary?

    var body: some View {
        HStack(spacing: 8) {
            NavigationLink(value: TodayRoute.recovery) {
                recoveryTile
            }
            NavigationLink(value: TodayRoute.strain) {
                strainTile
            }
            NavigationLink(value: TodayRoute.sleep) {
                sleepTile
            }
        }
        .buttonStyle(.plain)
        .card()
    }

    private var recoveryTile: some View {
        let recovery = today?.recovery
        return RingTile(
            title: "Recovery",
            value: recovery.map { "\($0.score)%" } ?? "–",
            progress: recovery?.progress ?? 0,
            color: recovery?.level.color ?? AppColor.line
        )
    }

    private var strainTile: some View {
        let strain = today?.strain.hasHeartRates == true ? today?.strain : nil
        return RingTile(
            title: "Strain",
            value: strain.map { $0.score.formatted(.number.precision(.fractionLength(1))) } ?? "–",
            progress: strain?.progress ?? 0,
            color: AppColor.accent
        )
    }

    private var sleepTile: some View {
        let night = today?.night
        return RingTile(
            title: "Sleep",
            value: night.map { TimeFormat.clock($0.asleepDuration) } ?? "–",
            progress: night?.performance ?? 0,
            color: AppColor.accentSecondary
        )
    }
}
