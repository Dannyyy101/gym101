import SwiftUI

/// The daily nutrition overview (decision 0046): the selected day's calories, macros, tracked
/// food, and further nutrients.
struct NutritionPage: View {
    @State private var selectedDay = Date.now
    @State private var isCalendarShown = false
    @State private var isSearchShown = false

    var body: some View {
        TabNavigationStack {
            List {
                Section {
                    header
                        .plainListRow()
                }
                .listSectionSeparator(.hidden)
                NutritionDayContent(day: selectedDay)
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(20)
            .contentMargins(.horizontal, 0, for: .scrollContent)
            .contentMargins(.top, 8, for: .scrollContent)
            .scrollContentBackground(.hidden)
            .scrollIndicators(.hidden)
            .pageBackground()
            .navigationTitle("Nutrition")
            .profileAvatarToolbar()
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $isCalendarShown) {
            DayCalendarSheet(selectedDay: $selectedDay)
        }
        .sheet(isPresented: $isSearchShown) {
            FoodSearchSheet(day: selectedDay)
        }
    }

    private var header: some View {
        HStack {
            DayButton(day: selectedDay) { isCalendarShown = true }
            Spacer()
            IconButton(systemImage: "plus", accessibilityLabel: "Add food") { isSearchShown = true }
        }
        .padding(.leading, 4)
    }
}

#Preview {
    NutritionPage()
        .previewEnvironment()
}
