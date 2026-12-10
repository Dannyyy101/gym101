import SwiftUI

/// A planned training of the selected day. Opens its page.
struct PlannedTrainingRow: View {
    let entry: PlannedEntry

    var body: some View {
        if entry.invitation == nil {
            NavigationLink(value: PlannedTrainingRoute(
                plannedTrainingID: entry.plannedTrainingID, originalDate: entry.occurrence.originalDate
            )) { content }
                .buttonStyle(.plain)
        } else {
            NavigationLink(value: InvitedTrainingRoute(
                plannedTrainingID: entry.plannedTrainingID, originalDate: entry.occurrence.originalDate
            )) { content }
                .buttonStyle(.plain)
        }
    }

    private var content: some View {
        HStack(spacing: 12) {
            Image(systemName: entry.invitation == nil ? "circle.dashed" : "person.2.fill")
                .font(AppFont.iconMedium)
                .foregroundStyle(AppColor.textMuted)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.templateName)
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.text)
                Text(detail)
                    .font(AppFont.subheadline)
                    .foregroundStyle(AppColor.textMuted)
            }
            Spacer()
            if entry.repeats {
                Image(systemName: "repeat")
                    .font(AppFont.subheadlineStrong)
                    .foregroundStyle(AppColor.textMuted)
                    .accessibilityLabel("Repeats")
            }
            Image(systemName: "chevron.right")
                .font(AppFont.iconSmall)
                .foregroundStyle(AppColor.textMuted)
        }
        .card()
        .contentShape(Rectangle())
    }

    private var detail: String {
        guard let invitation = entry.invitation else { return "Planned" }
        return invitation.isPending ? "@\(invitation.hostUsername) invited you" : "With @\(invitation.hostUsername)"
    }
}
