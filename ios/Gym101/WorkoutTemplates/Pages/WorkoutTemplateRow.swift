import SwiftUI

/// A template in the list: name, number of exercises and sets. The list adds the chevron.
struct WorkoutTemplateRow: View {
    let template: WorkoutTemplateRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(template.name)
                .font(AppFont.bodyStrong)
                .foregroundStyle(AppColor.text)
            Text(template.summary)
                .font(AppFont.subheadline)
                .foregroundStyle(AppColor.textMuted)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}
