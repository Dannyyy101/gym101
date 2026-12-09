import Foundation

extension Vital {
    var title: String {
        switch self {
        case .respiratoryRate: "RR"
        case .restingHeartRate: "RHR"
        case .heartRateVariability: "HRV"
        case .oxygenSaturation: "SpO2"
        case .wristTemperature: "Temp"
        case .sleep: "Sleep"
        }
    }

    /// The title spelled out, for VoiceOver.
    var name: String {
        switch self {
        case .respiratoryRate: "Respiratory rate"
        case .restingHeartRate: "Resting heart rate"
        case .heartRateVariability: "Heart rate variability"
        case .oxygenSaturation: "Blood oxygen"
        case .wristTemperature: "Wrist temperature"
        case .sleep: "Sleep"
        }
    }

    var systemImage: String {
        switch self {
        case .respiratoryRate: "lungs.fill"
        case .restingHeartRate: "heart.fill"
        case .heartRateVariability: "waveform.path.ecg"
        case .oxygenSaturation: "drop.fill"
        case .wristTemperature: "thermometer.medium"
        case .sleep: "bed.double.fill"
        }
    }

    /// `nil` where the formatted value already contains it.
    var unit: String? {
        switch self {
        case .respiratoryRate: "rpm"
        case .restingHeartRate: "bpm"
        case .heartRateVariability: "ms"
        case .oxygenSaturation: "%"
        case .wristTemperature: "°C"
        case .sleep: nil
        }
    }

    /// A value of this vital as text, e.g. "17.1" or "6h 47m".
    func text(for value: Double) -> String {
        switch self {
        case .sleep: TimeFormat.words(value)
        case .oxygenSaturation: oneDecimal(value * 100)
        case .respiratoryRate, .restingHeartRate, .heartRateVariability, .wristTemperature: oneDecimal(value)
        }
    }

    private func oneDecimal(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)))
    }
}
