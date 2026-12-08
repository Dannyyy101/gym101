/// The raw `entity_type` string of a feed item, known to this app version or not (decision 0015).
enum EntityTypeName {
    static func of(_ payload: Components.Schemas.FeedItem.EntityTypePayload) -> String {
        payload.value1?.rawValue ?? payload.value2 ?? ""
    }
}
