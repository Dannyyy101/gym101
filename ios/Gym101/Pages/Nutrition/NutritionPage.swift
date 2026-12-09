import SwiftUI

/// The daily nutrition overview (decision 0046): the selected day's calories, macros, tracked
/// food, and further nutrients.
struct NutritionPage: View {
    @State private var selectedDay = Date.now
    @State private var isCalendarShown = false

    var body: some View {
        TabNavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    DayButton(day: selectedDay) { isCalendarShown = true }
                        .padding(.horizontal, 4)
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
    }
}

#Preview {
    NutritionPage()
        .previewEnvironment()
}
