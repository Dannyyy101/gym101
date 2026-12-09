import Foundation

/// Searches the foods of the API by name or brand (decision 0046).
struct FoodSearcher {
    /// Shortest query the API accepts.
    static let minimumQueryLength = 2

    let client: Client

    func search(_ query: String) async throws -> [Components.Schemas.Food] {
        try await client.searchFoods(query: .init(query: query)).ok.body.json
    }
}
