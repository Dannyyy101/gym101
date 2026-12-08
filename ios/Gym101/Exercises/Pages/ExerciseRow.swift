import SwiftUI

/// An exercise in the list: name, equipment and tracking type. The list adds the chevron.
struct ExerciseRow: View {
    let exercise: ExerciseRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(exercise.name)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.text)
            Text(subtitle)
                .font(.system(size: 13))
                .foregroundStyle(AppColor.textMuted)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    private var subtitle: String {
        var parts = [
            Equipment.displayName(of: exercise.equipmentValue),
            TrackingType.displayName(of: exercise.trackingTypeValue),
        ]
        if exercise.unilateral {
            parts.append("Per Side")
        }
        return parts.joined(separator: " · ")
    }
}
