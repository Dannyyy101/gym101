import SwiftUI

/// All body weights in Apple Health, newest first. Tap + to log one (decision 0080).
struct WeightPage: View {
    @Environment(WeightModel.self) private var model
    @Environment(\.healthStore) private var healthStore
    @State private var isAdding = false

    var body: some View {
        List {
            entrySection
        }
        .listStyle(.insetGrouped)
        .contentMargins(.horizontal, 0, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
        .overlay { emptyState }
        .refreshable { await model.load(from: healthStore) }
        .pageBackground()
        .navigationTitle("Weight")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add Weight", systemImage: "plus") { isAdding = true }
            }
        }
        .sheet(isPresented: $isAdding) {
            AddWeightSheet()
        }
    }

    /// Shown in place of the list while there are no weights, like "No Notes" in Notes.
    @ViewBuilder
    private var emptyState: some View {
        if model.hasLoaded && model.entries.isEmpty {
            ContentUnavailableView(
                "No Weight",
                systemImage: "scalemass",
                description: Text("Tap + to log your weight.")
            )
        }
    }

    private var entrySection: some View {
        Section {
            ForEach(Array(model.entries.enumerated()), id: \.element.id) { index, entry in
                WeightRow(entry: entry)
                    .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                    .listRowBackground(CardRowBackground(position: .of(index: index, count: model.entries.count)))
                    .listRowSeparatorTint(AppColor.line)
            }
        }
        .listSectionSeparator(.hidden)
    }
}
