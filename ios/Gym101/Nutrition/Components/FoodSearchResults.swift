import SwiftUI

/// What the search shows below the field: a hint, a spinner, the results, or a message.
struct FoodSearchResults: View {
    enum Phase {
        case idle
        case loading
        case failed
        case loaded([Components.Schemas.Food])
    }

    let phase: Phase

    var body: some View {
        switch phase {
        case .idle:
            message("Type at least \(FoodSearcher.minimumQueryLength) letters to search.")
        case .loading:
            ProgressView()
                .tint(AppColor.textMuted)
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
        case .failed:
            message("The search failed. Check your connection and try again.")
        case .loaded(let foods) where foods.isEmpty:
            message("No food found.")
        case .loaded(let foods):
            list(foods)
        }
    }

    private func list(_ foods: [Components.Schemas.Food]) -> some View {
        VStack(spacing: 12) {
            ForEach(foods, id: \.id) { food in
                if food.id != foods.first?.id {
                    RowDivider()
                }
                NavigationLink(value: food) {
                    FoodSearchRow(food: food)
                }
                .buttonStyle(.plain)
            }
        }
        .card()
    }

    private func message(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 15))
            .foregroundStyle(AppColor.textMuted)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, 24)
    }
}
