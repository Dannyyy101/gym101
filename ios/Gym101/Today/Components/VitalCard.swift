import SwiftUI

/// One vital with its value, its status, and where it lies in the normal range.
struct VitalCard: View {
    let reading: VitalReading

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 10) {
                header
                value
                status
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VitalGauge(reading: reading)
        }
        .card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var header: some View {
        Label(reading.vital.title, systemImage: reading.vital.systemImage)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(AppColor.textMuted)
    }

    private var value: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(valueText)
                .font(.system(size: 24, weight: .bold).monospacedDigit())
                .foregroundStyle(AppColor.text)
            if let unit = reading.vital.unit, reading.value != nil {
                Text(unit)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppColor.textMuted)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    private var status: some View {
        HStack(spacing: 4) {
            if let status = reading.status {
                Image(systemName: status.systemImage)
            }
            Text(statusText)
        }
        .font(.system(size: 13, weight: .semibold))
        .foregroundStyle(reading.status?.color ?? AppColor.textMuted)
        .lineLimit(1)
    }

    private var valueText: String {
        reading.value.map(reading.vital.text) ?? "–"
    }

    private var statusText: String {
        if reading.value == nil {
            return "No data"
        }
        return reading.status?.title ?? "No range yet"
    }

    private var accessibilityText: String {
        let unit = reading.value == nil ? nil : reading.vital.unit
        return [reading.vital.name, reading.value.map(reading.vital.text), unit, statusText]
            .compactMap { $0 }
            .joined(separator: " ")
    }
}
