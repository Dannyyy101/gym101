import Foundation
import OpenAPIRuntime

/// Reads RFC 3339 timestamps with and without fractional seconds (the server leaves the
/// fraction out when it is zero) and writes them with fractional seconds.
struct FlexibleISO8601DateTranscoder: DateTranscoder {
    private static let withFraction = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
    private static let withoutFraction = Date.ISO8601FormatStyle()

    func encode(_ date: Date) throws -> String {
        Self.withFraction.format(date)
    }

    func decode(_ string: String) throws -> Date {
        if let date = try? Self.withFraction.parse(string) {
            return date
        }
        return try Self.withoutFraction.parse(string)
    }
}
