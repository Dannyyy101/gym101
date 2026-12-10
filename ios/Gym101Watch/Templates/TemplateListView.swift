import SwiftUI

/// The templates sent by the iPhone; tapping one starts it as a training (decision 0061).
struct TemplateListView: View {
    @Environment(CatalogStore.self) private var catalogStore
    @Environment(TrainingStore.self) private var trainingStore

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Templates")
        }
    }

    @ViewBuilder
    private var content: some View {
        if let catalog = catalogStore.catalog {
            if catalog.templates.isEmpty {
                ContentUnavailableView(
                    "No Templates", systemImage: "dumbbell",
                    description: Text("Create a template in gym101 on your iPhone.")
                )
            } else {
                list(of: catalog)
            }
        } else {
            ContentUnavailableView(
                "Open gym101 on iPhone", systemImage: "iphone",
                description: Text("Your templates appear here once gym101 on your iPhone has sent them.")
            )
        }
    }

    private func list(of catalog: TrainingCatalog) -> some View {
        List(catalog.templates) { template in
            Button {
                trainingStore.start(template, exercises: catalog.exercises)
            } label: {
                TemplateRow(template: template)
            }
        }
    }
}
