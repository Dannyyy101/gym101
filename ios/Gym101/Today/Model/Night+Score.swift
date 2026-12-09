import Foundation

/// The sleep score (decision 0041): how good a night was, 0 to 100, from three parts.
extension Night {
    /// Share of the time in bed spent asleep that counts as fully efficient.
    static let efficientShare = 0.9
    /// Share of the sleep spent in deep and REM that counts as fully restorative.
    static let restorativeShare = 0.4

    /// 0 to 100. Duration weighs 0.5, efficiency 0.25, restorative sleep 0.25. Without stages,
    /// restorative sleep is left out and the others weigh more.
    var score: Int {
        let weighted = scoreParts
        let totalWeight = weighted.reduce(0) { $0 + $1.weight }
        let sum = weighted.reduce(0) { $0 + $1.weight * $1.value }
        return Int((sum / totalWeight).rounded())
    }

    private var scoreParts: [(weight: Double, value: Double)] {
        var parts = [(weight: 0.5, value: durationScore), (weight: 0.25, value: efficiencyScore)]
        if hasStages {
            parts.append((weight: 0.25, value: restorativeScore))
        }
        return parts
    }

    /// Time asleep against the sleep need.
    private var durationScore: Double {
        100 * min(asleepDuration / Self.sleepNeed, 1)
    }

    /// Time asleep against the time in bed, full score from 90 %.
    private var efficiencyScore: Double {
        guard interval.duration > 0 else { return 0 }
        return 100 * min(asleepDuration / interval.duration / Self.efficientShare, 1)
    }

    /// Deep and REM sleep against all sleep, full score from 40 %.
    private var restorativeScore: Double {
        guard asleepDuration > 0 else { return 0 }
        let restorative = duration(of: .deep) + duration(of: .rem)
        return 100 * min(restorative / asleepDuration / Self.restorativeShare, 1)
    }
}
