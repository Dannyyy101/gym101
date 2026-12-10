import SwiftData
import SwiftUI

/// Changes the amount and time of a tracked food, or deletes it (decision 0065).
struct FoodEntryFormPage: View {
    let entry: FoodEntryRecord
    @State private var amountText: String
    @State private var eatenAt: Date
    @State private var isConfirmingDelete = false
    @State private var saveFailed = false
    private let initialAmountText: String
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(SyncCoordinator.self) private var sync

    init(entry: FoodEntryRecord) {
        self.entry = entry
        let text = entry.amountGrams.formatted(.number.grouping(.never).precision(.fractionLength(0...1)))
        initialAmountText = text
        _amountText = State(initialValue: text)
        _eatenAt = State(initialValue: entry.eatenAt)
    }

    /// The entered grams. The stored amount while the text is untouched, because the text is rounded.
    private var amount: Double? {
        amountText == initialAmountText ? entry.amountGrams : AmountInput.number(from: amountText)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(entry.name)
                        .font(AppFont.bodyStrong)
                        .foregroundStyle(AppColor.text)
                        .card()
                    amountCard
                    preview
                    if saveFailed {
                        Text("Saving failed. Try again.")
                            .font(AppFont.subheadline)
                            .foregroundStyle(AppColor.destructive)
                    }
                    DestructiveRowButton(title: "Delete Food") { isConfirmingDelete = true }
                }
                .padding(20)
            }
            .scrollIndicators(.hidden)
            .pageBackground()
            .navigationTitle("Edit Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: save)
                        .disabled(amount == nil)
                }
            }
            .confirmationDialog("Delete this food?", isPresented: $isConfirmingDelete) {
                Button("Delete Food", role: .destructive, action: delete)
            }
        }
        .tint(AppColor.text)
    }

    private var amountCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Amount")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textMuted)
                Spacer()
                FormTextField(placeholder: "100", text: $amountText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 90)
                Text("g")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textMuted)
            }
            RowDivider()
            DatePicker("Time", selection: $eatenAt, displayedComponents: .hourAndMinute)
                .font(AppFont.body)
                .foregroundStyle(AppColor.textMuted)
        }
        .card()
    }

    private var preview: some View {
        let factor = (amount ?? 0) / entry.amountGrams
        return VStack(spacing: 12) {
            StatRow(label: "Calories", value: "\(AmountFormat.whole(entry.energyKcal * factor)) kcal")
            RowDivider()
            StatRow(label: "Carbs", value: AmountFormat.grams(entry.carbohydrates * factor))
            RowDivider()
            StatRow(label: "Protein", value: AmountFormat.grams(entry.protein * factor))
            RowDivider()
            StatRow(label: "Fat", value: AmountFormat.grams(entry.fat * factor))
        }
        .card()
    }

    private func save() {
        guard let amount else { return }
        do {
            try FoodEntryStore.update(entry, amountGrams: amount, eatenAt: eatenAt, in: context)
            sync.requestSync()
            dismiss()
        } catch {
            context.rollback()
            saveFailed = true
        }
    }

    private func delete() {
        do {
            try FoodEntryStore.delete(entry, in: context)
            sync.requestSync()
            dismiss()
        } catch {
            context.rollback()
            saveFailed = true
        }
    }
}
