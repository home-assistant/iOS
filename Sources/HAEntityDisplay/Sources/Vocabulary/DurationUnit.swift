import Foundation

/// The units a duration sensor is written in words for, the frontend's `DURATION_UNITS`
/// (`format_duration.ts`). A duration in any other unit reads as a plain number with its unit.
public enum DurationUnit: String, CaseIterable, Hashable, Sendable {
    case minutes = "min"
    case hours = "h"
    case days = "d"
}
