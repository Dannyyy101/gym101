import SwiftUI

/// What Apple Health has to have before the biological age can be shown.
struct MissingRequirementsList: View {
    let requirements: [BiologicalAgeRequirement]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Missing in Apple Health")
                .font(AppFont.bodyStrong)
                .foregroundStyle(AppColor.text)
            ForEach(requirements, id: \.self) { requirement in
                Label(requirement.title, systemImage: "circle.dashed")
                    .font(AppFont.subheadline)
                    .foregroundStyle(AppColor.textMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
