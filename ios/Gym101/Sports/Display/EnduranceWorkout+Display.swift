extension EnduranceWorkout {
    /// Name of the workout as Apple's Workout app writes it, e.g. "Outdoor Run".
    var title: String {
        switch (sport, location) {
        case (.run, .indoor): "Indoor Run"
        case (.run, .outdoor): "Outdoor Run"
        case (.run, _): "Run"
        case (.bike, .indoor): "Indoor Cycle"
        case (.bike, .outdoor): "Outdoor Cycle"
        case (.bike, _): "Cycle"
        case (.swim, .pool): "Pool Swim"
        case (.swim, .openWater): "Open Water Swim"
        case (.swim, _): "Swim"
        }
    }

    /// Distance and average, e.g. "6.1 km · 5:52 /km". Only the duration if it has no distance.
    var summary: String {
        guard let distance = distanceInMeters, distance > 0 else { return EnduranceFormat.duration(duration) }
        return "\(EnduranceFormat.distance(distance, of: sport)) · "
            + EnduranceFormat.average(duration: duration, distanceInMeters: distance, of: sport)
    }
}
