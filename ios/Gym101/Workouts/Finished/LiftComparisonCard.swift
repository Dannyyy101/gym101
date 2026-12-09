import SwiftUI

/// The workout's volume told as a number of heavy things, with a picture of the thing.
struct LiftComparisonCard: View {
    let comparison: LiftComparison

    var body: some View {
        VStack(spacing: 12) {
            Image(comparison.object.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 160)
                .accessibilityHidden(true)
            Text(comparison.sentence)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AppColor.text)
                .multilineTextAlignment(.center)
            Text("A \(comparison.object.singular) weighs about \(Int(comparison.object.weightKg)) kg.")
                .font(.system(size: 14))
                .foregroundStyle(AppColor.textMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .card()
        .accessibilityElement(children: .combine)
    }
}
