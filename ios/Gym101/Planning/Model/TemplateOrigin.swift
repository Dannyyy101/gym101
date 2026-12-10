import Foundation

/// Which template a template goes back to, to tell whether the user already has it: they have it
/// if one of their templates is that one or a copy of it (decision 0064).
struct TemplateOrigin {
    let id: UUID

    /// A copy keeps the origin of what it was copied from, so copies of copies count too.
    init(of template: InvitationContent.Template) {
        id = template.originID ?? template.id
    }

    /// The user's template with this origin, `nil` if they have none. Deleted ones don't count.
    func template(in templates: [WorkoutTemplateRecord]) -> WorkoutTemplateRecord? {
        let visible = templates.filter { $0.pendingChange != .delete }
        return visible.first { $0.id == id } ?? visible.first { $0.originID == id }
    }
}
