import Foundation
import HealthKit

/// A stretch of one sleep stage, recorded by one source.
struct SleepSegment {
    let stage: SleepStage
    let interval: DateInterval
    /// Bundle id of the app or device that recorded it.
    let sourceID: String

    /// The sleep analysis samples as segments. Samples of unknown stages are left out.
    static func segments(from samples: [HKSample]) -> [SleepSegment] {
        samples.compactMap { sample in
            guard let categorySample = sample as? HKCategorySample,
                  let stage = SleepStage(value: categorySample.value) else { return nil }
            return SleepSegment(
                stage: stage,
                interval: DateInterval(start: sample.startDate, end: max(sample.startDate, sample.endDate)),
                sourceID: sample.sourceRevision.source.bundleIdentifier
            )
        }
    }
}
