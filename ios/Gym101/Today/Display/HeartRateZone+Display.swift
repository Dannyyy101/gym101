import SwiftUI

extension HeartRateZone {
    var name: String {
        "Zone \(rawValue)"
    }

    /// The zone's range as a share of the maximum heart rate, e.g. "70–80 %".
    var range: String {
        let lower = Int((lowerBound * 100).rounded())
        return "\(lower)–\(lower + 10) %"
    }

    /// From muted for easy zones to the full accent for the hardest.
    var color: Color {
        AppColor.accent.opacity(0.2 * Double(rawValue))
    }
}
