import Foundation

/// Text for distances, paces and speeds of runs, rides and swims. Runs and rides are measured in
/// kilometers, swims in meters, like the Workout app does it in metric regions.
enum EnduranceFormat {
    /// The number of a distance, e.g. "12.4" for a run or "1,500" for a swim.
    static func distanceValue(_ meters: Double, of sport: EnduranceSport) -> String {
        sport == .swim
            ? meters.formatted(.number.precision(.fractionLength(0)))
            : (meters / 1000).formatted(.number.precision(.fractionLength(1)))
    }

    /// The unit of a distance: "m" for swims, "km" otherwise.
    static func distanceUnit(of sport: EnduranceSport) -> String {
        sport == .swim ? "m" : "km"
    }

    /// A distance with its unit, e.g. "6.1 km".
    static func distance(_ meters: Double, of sport: EnduranceSport) -> String {
        "\(distanceValue(meters, of: sport)) \(distanceUnit(of: sport))"
    }

    /// The pace of a run ("5:48 /km") or swim ("2:05 /100 m"), or the speed of a ride ("28.5 km/h").
    static func average(duration: TimeInterval, distanceInMeters meters: Double, of sport: EnduranceSport) -> String {
        guard meters > 0, duration > 0 else { return "–" }
        return switch sport {
        case .run: "\(minutesAndSeconds(duration / (meters / 1000))) /km"
        case .swim: "\(minutesAndSeconds(duration / (meters / 100))) /100 m"
        case .bike: "\((meters / 1000 / (duration / 3600)).formatted(.number.precision(.fractionLength(1)))) km/h"
        }
    }

    /// A workout's time, e.g. "35:47" or "1:08:15".
    static func duration(_ duration: TimeInterval) -> String {
        duration >= 3600
            ? Duration.seconds(duration).formatted(.time(pattern: .hourMinuteSecond))
            : minutesAndSeconds(duration)
    }

    private static func minutesAndSeconds(_ duration: TimeInterval) -> String {
        Duration.seconds(duration).formatted(.time(pattern: .minuteSecond))
    }
}
