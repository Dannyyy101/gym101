import SwiftUI

/// A template on the Training page: icon, name, and size on a card with a warm accent glow.
/// Tapping it opens the template; its "⋯" menu offers "Edit" and "Delete Template".
struct TemplateCard: View {
    let template: WorkoutTemplateRecord
    @Environment(\.modelContext) private var modelContext
    @Environment(SyncCoordinator.self) private var sync
    @State private var isEditing = false
    @State private var isConfirmingDelete = false

    var body: some View {
        NavigationLink {
            WorkoutTemplateDetailPage(template: template)
        } label: {
            content
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            menu
                .padding(14)
        }
        .sheet(isPresented: $isEditing) {
            WorkoutTemplateFormPage(template: template)
        }
        .confirmationDialog("Delete this template?", isPresented: $isConfirmingDelete) {
            Button("Delete Template", role: .destructive, action: delete)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(AppColor.accent)
            Spacer(minLength: 0)
            Text(template.name)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(AppColor.text)
                .lineLimit(1)
            Text(template.summary)
                .font(.system(size: 14))
                .foregroundStyle(AppColor.textMuted)
                .lineLimit(1)
        }
        .padding(18)
        .frame(width: 230, height: 180, alignment: .leading)
        .background(background)
        .overlay(shape.stroke(AppColor.line, lineWidth: 1))
        .contentShape(shape)
    }

    private var background: some View {
        ZStack {
            shape.fill(AppColor.surface)
            shape.fill(
                LinearGradient(
                    colors: [AppColor.accent.opacity(0.16), .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
    }

    private var menu: some View {
        Menu {
            Button("Edit", systemImage: "pencil") { isEditing = true }
            Button("Delete Template", systemImage: "trash", role: .destructive) { isConfirmingDelete = true }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColor.textMuted)
                .frame(width: 34, height: 34)
                .background(AppColor.line, in: Circle())
        }
        .accessibilityLabel("More for \(template.name)")
    }

    /// Hides the template right away; the sync deletes it on the server.
    private func delete() {
        do {
            try WorkoutTemplateStore.delete(template, in: modelContext)
            sync.requestSync()
        } catch {
            assertionFailure("Deleting the template failed: \(error)")
        }
    }
}
