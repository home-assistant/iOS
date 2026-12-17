import Foundation

/// The fields of a ``DurationData``, from the largest to the smallest.
enum DurationField: CaseIterable {
    case days
    case hours
    case minutes
    case seconds
    case milliseconds

    func value(in duration: DurationData) -> Double? {
        switch self {
        case .days: return duration.days
        case .hours: return duration.hours
        case .minutes: return duration.minutes
        case .seconds: return duration.seconds
        case .milliseconds: return duration.milliseconds
        }
    }

    var unit: Duration.UnitsFormatStyle.Unit {
        switch self {
        case .days: return .days
        case .hours: return .hours
        case .minutes: return .minutes
        case .seconds: return .seconds
        case .milliseconds: return .milliseconds
        }
    }

    /// A whole number of this field as a `Duration`.
    func duration(_ value: Double) -> Duration {
        // Durations beyond what 64 bits of milliseconds hold are clamped rather than trapped on.
        let limit = 9.0e15
        let count = Int64(max(-limit, min(limit, value)))
        switch self {
        case .days: return .seconds(count * 86400)
        case .hours: return .seconds(count * 3600)
        case .minutes: return .seconds(count * 60)
        case .seconds: return .seconds(count)
        case .milliseconds: return .milliseconds(count)
        }
    }
}
