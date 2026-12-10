import SwiftData
import SwiftUI

/// The food tracked on the day, ordered by time, as a section of a `List`. Tap a row to edit it,
/// swipe left to delete it.
struct FoodTimelineSection: View {
    let entries: [FoodEntryRecord]
    @State private var editedEntry: FoodEntryRecord?
    @Environment(\.modelContext) private var context
    @Environment(SyncCoordinator.self) private var sync

    var body: some View {
        Section {
            if entries.isEmpty {
                emptyRow
            } else {
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    row(entry)
                        .cardListRow(.of(index: index, count: entries.count))
                }
                .onDelete(perform: delete)
            }
        } header: {
            SectionLabel("Timeline")
        }
        .listSectionSeparator(.hidden)
        .sheet(item: $editedEntry) { entry in
            FoodEntryFormPage(entry: entry)
        }
    }

    private var emptyRow: some View {
        Text("Nothing tracked on this day")
            .font(AppFont.body)
            .foregroundStyle(AppColor.textMuted)
            .padding(.vertical, 16)
            .cardListRow(.only)
    }

    private func row(_ entry: FoodEntryRecord) -> some View {
        Button { editedEntry = entry } label: {
            FoodTimelineRow(entry: entry)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
    }

    /// Deletes the swiped entries; the sync then deletes them on the server.
    private func delete(at offsets: IndexSet) {
        do {
            for entry in offsets.map({ entries[$0] }) {
                try FoodEntryStore.delete(entry, in: context)
            }
            sync.requestSync()
        } catch {
            assertionFailure("Deleting the food failed: \(error)")
        }
    }
}
