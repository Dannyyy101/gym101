import SwiftUI

/// The daily nutrition overview (decision 0046): the selected day's calories, macros, tracked
/// food, and further nutrients.
struct NutritionPage: View {
    @State private var selectedDay = Date.now
    @State private var isCalendarShown = false
    @State private var isSearchShown = false

    var body: some View {
        TabNavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        DayButton(day: selectedDay) { isCalendarShown = true }
                        Spacer()
                        IconButton(systemImage: "plus", accessibilityLabel: "Add food") { isSearchShown = true }
                    }
                    .padding(.leading, 4)
                    NutritionDayContent(day: selectedDay)
                }
                .padding(.vertical, 8)
            }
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
}

#Preview {
    NutritionPage()
        .previewEnvironment()
}
