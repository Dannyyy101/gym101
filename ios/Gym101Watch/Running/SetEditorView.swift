import SwiftUI

/// Changes the values of a set, one stepper per value. Every change is kept right away.
struct SetEditorView: View {
    let setID: UUID
    let fields: [SetField]
    @Environment(TrainingStore.self) private var store

    var body: some View {
        List {
            ForEach(fields, id: \.self) { field in
                Stepper(value: binding(for: field), in: 0...10_000, step: field.step) {
                    VStack(spacing: 2) {
                        Text(field.title)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(values.map(field.text) ?? "–")
                            .font(.headline)
                            .monospacedDigit()
                    }
                }
            }
        }
    }

    /// `nil` once the set is gone, e.g. after the training ended on the iPhone.
    private var values: TemplateSetValue? {
        store.state?.training.set(setID)?.values
    }

    private func binding(for field: SetField) -> Binding<Double> {
        Binding(
            get: { values.flatMap(field.value) ?? 0 },
            set: { newValue in
                guard let values else { return }
                store.update { $0.setValues(field.setting(newValue, in: values), setID: setID) }
            }
        )
    }
}
