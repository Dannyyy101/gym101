/// Why `HealthStore` couldn't do what it was asked.
enum HealthStoreError: Error {
    /// Only values of quantity types can be saved.
    case notAQuantityType
}
