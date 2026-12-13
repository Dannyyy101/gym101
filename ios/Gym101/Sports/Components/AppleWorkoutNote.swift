import SwiftUI

/// Tells that the workouts of an endurance sport start in Apple's Workout app, not in gym101.
struct AppleWorkoutNote: View {
    let sport: EnduranceSport

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: "applewatch")
                .font(AppFont.iconMedium)
                .foregroundStyle(AppColor.text)
                .frame(width: 40, height: 40)
                .background(AppColor.line, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(sport.pluralName) Start in Apple Workout")
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.text)
                Text("Start a \(sport.singularName) in the Workout app on your Apple Watch or iPhone. "
                    + "Finished \(sport.pluralName.lowercased()) show up here and are posted to your Feed.")
                    .font(AppFont.subheadline)
                    .foregroundStyle(AppColor.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
