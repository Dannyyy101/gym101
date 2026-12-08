import SwiftUI

/// A template in the list: name, number of exercises and sets. The list adds the chevron.
struct WorkoutTemplateRow: View {
    let template: WorkoutTemplateRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(template.name)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.text)
            Text(template.summary)
                .font(.system(size: 13))
                .foregroundStyle(AppColor.textMuted)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}
