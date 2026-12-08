import SwiftData
import SwiftUI

/// The templates section of the Training page: "Templates" with "⋯" (show all as a list) and
/// "+" (new template), then the templates as cards that scroll sideways.
struct TemplateShelf: View {
    @Query(filter: WorkoutTemplateRecord.visible, sort: \WorkoutTemplateRecord.name)
    private var templates: [WorkoutTemplateRecord]
    @State private var isCreating = false
    @State private var isShowingAll = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            if templates.isEmpty {
                emptyCard
            } else {
                cards
            }
        }
        .sheet(isPresented: $isCreating) {
            WorkoutTemplateFormPage(template: nil)
        }
        .navigationDestination(isPresented: $isShowingAll) {
            WorkoutTemplateListPage()
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Text("Templates")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AppColor.text)
            Spacer()
            Menu {
                Button("Show All Templates", systemImage: "list.bullet") { isShowingAll = true }
            } label: {
                circleLabel(systemImage: "ellipsis")
            }
            .accessibilityLabel("More")
            Button {
                isCreating = true
            } label: {
                circleLabel(systemImage: "plus")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("New Template")
        }
    }

    private var cards: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 12) {
                ForEach(templates) { template in
                    TemplateCard(template: template)
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .scrollTargetBehavior(.viewAligned)
    }

    /// Shown while there are no templates, with a dashed border like an empty slot.
    private var emptyCard: some View {
        Button {
            isCreating = true
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(AppColor.accent)
                    .frame(width: 52, height: 52)
                    .background(AppColor.line, in: Circle())
                Text("No templates yet. Tap to create one.")
                    .font(.system(size: 15))
                    .foregroundStyle(AppColor.textMuted)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(AppColor.line, style: StrokeStyle(lineWidth: 1.5, dash: [6, 6]))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func circleLabel(systemImage: String) -> some View {
        Image(systemName: systemImage)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(AppColor.text)
            .frame(width: 44, height: 44)
            .background(AppColor.surface, in: Circle())
            .overlay(Circle().stroke(AppColor.line, lineWidth: 1))
    }
}
