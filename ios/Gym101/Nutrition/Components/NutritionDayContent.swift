import SwiftData
import SwiftUI

/// The overview of one day: calories, macros, the timeline of tracked food, and more nutrients.
/// Its sections belong into a `List`.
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
        Section {
            CaloriesCard(energyKcal: totals.energyKcal)
                .plainListRow()
        }
        .listSectionSeparator(.hidden)
        Section {
            MacrosCard(totals: totals)
                .plainListRow()
        }
        .listSectionSeparator(.hidden)
        FoodTimelineSection(entries: entries)
        Section {
            MoreNutrientsCard(totals: totals)
                .plainListRow()
        } header: {
            SectionLabel("More nutrients")
        }
        .listSectionSeparator(.hidden)
    }
}
