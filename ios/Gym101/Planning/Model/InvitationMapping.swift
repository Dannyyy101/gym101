import Foundation

/// Converts received invitations of the API into stored ones.
enum InvitationMapping {
    /// `nil` if the invitation has a value this app version can't read.
    static func makeRecord(
        from invitation: Components.Schemas.PageReceivedInvitation.ItemsPayloadPayload
    ) -> TrainingInvitationRecord? {
        guard let id = UUID(uuidString: invitation.plannedTraining.value2.id),
              let content = content(of: invitation),
              let data = try? JSONEncoder().encode(content) else { return nil }
        return TrainingInvitationRecord(
            plannedTrainingID: id,
            hostUsername: invitation.host.username,
            hostPictureURL: invitation.host.pictureUrl,
            status: invitation.status.value1?.rawValue ?? invitation.status.value2 ?? "",
            contentData: data
        )
    }

    private static func content(
        of invitation: Components.Schemas.PageReceivedInvitation.ItemsPayloadPayload
    ) -> InvitationContent? {
        guard let schedule = PlannedTrainingMapping.schedule(of: invitation.plannedTraining.value1) else { return nil }
        let templates = [invitation.template] + invitation.replacementTemplates
        return InvitationContent(schedule: schedule, templates: templates.compactMap(template))
    }

    private static func template(_ template: Components.Schemas.WorkoutTemplate) -> InvitationContent.Template? {
        guard let record = WorkoutTemplateMapping.makeRecord(from: template) else { return nil }
        return InvitationContent.Template(
            id: record.id, name: record.name, exercises: record.exercises, originID: record.originID
        )
    }
}
