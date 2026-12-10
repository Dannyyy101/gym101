import Foundation

/// How training states and the catalog are packed into Watch Connectivity dictionaries
/// (decision 0061): each as JSON under its own key.
enum LinkMessage {
    static let stateKey = "trainingState"
    static let catalogKey = "trainingCatalog"

    static func encode<Value: Encodable>(_ value: Value) -> Data? {
        try? JSONEncoder().encode(value)
    }

    /// The training state in a received dictionary, `nil` if there is none.
    static func state(in dictionary: [String: Any]) -> TrainingState? {
        decode(TrainingState.self, from: dictionary[stateKey])
    }

    /// The catalog in a received dictionary, `nil` if there is none.
    static func catalog(in dictionary: [String: Any]) -> TrainingCatalog? {
        decode(TrainingCatalog.self, from: dictionary[catalogKey])
    }

    private static func decode<Value: Decodable>(_ type: Value.Type, from value: Any?) -> Value? {
        guard let data = value as? Data else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
