/// Something heavy the volume of a workout is compared with, e.g. "You lifted 14 gorillas"
/// (decision 0054).
struct LiftedObject {
    let singular: String
    let plural: String
    /// Rough weight, rounded so the comparison is easy to follow.
    let weightKg: Double
    /// Name of the image in the asset catalog.
    let imageName: String
}

extension LiftedObject {
    /// An adult male gorilla (silverback).
    static let gorilla = LiftedObject(singular: "gorilla", plural: "gorillas", weightKg: 160, imageName: "Gorilla")
}
