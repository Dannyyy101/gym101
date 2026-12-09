import Foundation

/// Finds the food with a scanned barcode through the API.
struct FoodBarcodeLookup {
    let client: Client

    /// The food, or `nil` if no food has this barcode.
    func food(barcode: String) async throws -> Components.Schemas.Food? {
        switch try await client.getFoodByBarcode(path: .init(barcode: barcode)) {
        case .ok(let ok): return try ok.body.json
        case .notFound: return nil
        default: throw FoodBarcodeLookupError.unexpectedResponse
        }
    }
}

enum FoodBarcodeLookupError: Error {
    case unexpectedResponse
}
