import SwiftData
import SwiftUI

/// The overview of one day: calories, macros, the timeline of tracked food, and more nutrients.
struct NutritionDayContent: View {
    @Query private var entries: [FoodEntryRecord]

    init(day: Date) {
        let interval = DayRange(from: day, through: day).interval
        let start = interval.start
        let end = interval.end
        _entries = Query(
            filter: #Predicate<FoodEntryRecord> {
                ($0.pendingChangeValue == nil || $0.pendingChangeValue != "delete") && $0.eatenAt >= start && $0.eatenAt < end
            },
            sort: \.eatenAt
        )
    }

    var body: some View {
        let totals = NutritionTotals(entries: entries)
        VStack(alignment: .leading, spacing: 20) {
            CaloriesCard(energyKcal: totals.energyKcal)
            MacrosCard(totals: totals)
            section("Timeline") { FoodTimelineCard(entries: entries) }
            section("More nutrients") { MoreNutrientsCard(totals: totals) }
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title)
                .padding(.horizontal, 4)
            content()
        }
    }
}
