import SwiftData
import SwiftUI

/// How much of a food was eaten. Saving tracks it for the selected day and starts a sync.
struct FoodAmountPage: View {
    let food: Components.Schemas.Food
    let day: Date
    let onSaved: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(SyncCoordinator.self) private var sync
    @State private var unit: AmountUnit
    @State private var amountText: String
    @State private var eatenAt: Date
    @State private var saveFailed = false

    init(food: Components.Schemas.Food, day: Date, onSaved: @escaping () -> Void) {
        self.food = food
        self.day = day
        self.onSaved = onSaved
        _eatenAt = State(initialValue: TrackingTime.now(on: day))
        let hasServing = food.servingGrams != nil
        _unit = State(initialValue: hasServing ? .serving : .grams)
        _amountText = State(initialValue: hasServing ? "1" : "100")
    }

    private var amount: Double? {
        AmountInput.grams(from: amountText, unit: unit, servingGrams: food.servingGrams)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                FoodSearchRow(food: food)
                    .card()
                amountCard
                preview
                if saveFailed {
                    Text("Saving failed. Try again.")
                        .font(.system(size: 13))
                        .foregroundStyle(AppColor.destructive)
                }
                Button("Add", action: save)
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(amount == nil)
            }
            .padding(.vertical, 8)
        }
        .scrollIndicators(.hidden)
        .contentMargins(.horizontal, 20, for: .scrollContent)
        .pageBackground()
        .navigationTitle("Amount")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var amountCard: some View {
        VStack(spacing: 12) {
            if let servingGrams = food.servingGrams {
                unitPicker(servingGrams: servingGrams)
                RowDivider()
            }
            HStack {
                Text("Amount")
                    .font(.system(size: 15))
                    .foregroundStyle(AppColor.textMuted)
                Spacer()
                FormTextField(placeholder: "100", text: $amountText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 90)
                Text(unit == .grams ? "g" : "×")
                    .font(.system(size: 15))
                    .foregroundStyle(AppColor.textMuted)
            }
            if unit == .serving, let amount {
                Text("= \(AmountFormat.grams(amount))")
                    .font(.system(size: 12))
                    .foregroundStyle(AppColor.textMuted)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            RowDivider()
            DatePicker("Time", selection: $eatenAt, displayedComponents: .hourAndMinute)
                .font(.system(size: 15))
                .foregroundStyle(AppColor.textMuted)
        }
        .card()
    }

    /// Grams or servings, with the size of one serving.
    private func unitPicker(servingGrams: Double) -> some View {
        Picker("Unit", selection: $unit) {
            Text("Grams").tag(AmountUnit.grams)
            Text("Serving (\(AmountFormat.grams(servingGrams)))").tag(AmountUnit.serving)
        }
        .pickerStyle(.segmented)
        .onChange(of: unit) { _, newUnit in
            amountText = newUnit == .serving ? "1" : servingGrams.formatted(.number.grouping(.never).precision(.fractionLength(0...1)))
        }
    }

    private var preview: some View {
        let factor = (amount ?? 0) / 100
        return VStack(spacing: 12) {
            StatRow(label: "Calories", value: "\(AmountFormat.whole(food.energyKcal * factor)) kcal")
            RowDivider()
            StatRow(label: "Carbs", value: AmountFormat.grams(food.carbohydrates * factor))
            RowDivider()
            StatRow(label: "Protein", value: AmountFormat.grams(food.protein * factor))
            RowDivider()
            StatRow(label: "Fat", value: AmountFormat.grams(food.fat * factor))
        }
        .card()
    }

    private func save() {
        guard let amount, let entry = FoodEntryFactory.makeEntry(of: food, amountGrams: amount, eatenAt: eatenAt) else {
            return
        }
        context.insert(entry)
        do {
            try context.save()
        } catch {
            context.delete(entry)
            saveFailed = true
            return
        }
        sync.requestSync()
        onSaved()
    }
}
