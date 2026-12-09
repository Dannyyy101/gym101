import SwiftUI

/// The energy left today as a bar with its percentage.
struct EnergyCard: View {
    /// 0 to 100 %, `nil` without data.
    let energy: Int?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "bolt.fill")
                .font(.system(size: 18))
                .foregroundStyle(color)
            SegmentedBar(progress: Double(energy ?? 0) / 100, color: color)
            Text(energy.map { "\($0)%" } ?? "–")
                .font(.system(size: 17, weight: .semibold).monospacedDigit())
                .foregroundStyle(AppColor.text)
        }
        .card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Energy: \(energy.map { "\($0)%" } ?? "no data")")
    }

    private var color: Color {
        energy.map { RecoveryLevel(score: $0).color } ?? AppColor.line
    }
}
