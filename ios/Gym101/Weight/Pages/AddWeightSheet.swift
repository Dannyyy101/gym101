import SwiftUI

/// Logs a body weight: saves it to Apple Health and reloads the weights (decision 0080).
struct AddWeightSheet: View {
    @Environment(WeightModel.self) private var model
    @Environment(\.healthStore) private var healthStore
    @Environment(\.dismiss) private var dismiss
    @State private var weightText = ""
    @State private var date = Date.now
    @State private var isSaving = false
    @State private var saveFailed = false

    /// The entered kilograms, `nil` unless it is a number above 0.
    private var kilograms: Double? {
        AmountInput.number(from: weightText)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    valuesCard
                    if saveFailed {
                        Text("Saving to Apple Health failed. Check that gym101 may write your weight in Settings > Health > Data Access & Devices.")
                            .font(AppFont.subheadline)
                            .foregroundStyle(AppColor.destructive)
                    }
                }
                .padding(20)
            }
            .scrollIndicators(.hidden)
            .pageBackground()
            .navigationTitle("Add Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", action: save)
                        .disabled(kilograms == nil || isSaving)
                }
            }
        }
        .tint(AppColor.text)
    }

    private var valuesCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Weight")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textMuted)
                Spacer()
                FormTextField(placeholder: "75.0", text: $weightText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 90)
                Text("kg")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textMuted)
            }
            RowDivider()
            DatePicker("Date", selection: $date, in: ...Date.now)
                .font(AppFont.body)
                .foregroundStyle(AppColor.textMuted)
        }
        .card()
    }

    private func save() {
        guard let kilograms else { return }
        isSaving = true
        saveFailed = false
        Task {
            do {
                try await healthStore.requestWriteAccess(to: [.bodyMass])
                try await healthStore.save(kilograms, of: .bodyMass, at: date)
                await model.load(from: healthStore)
                dismiss()
            } catch {
                saveFailed = true
                isSaving = false
            }
        }
    }
}
