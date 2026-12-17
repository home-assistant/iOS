import Foundation

/// The unit a relative time is counted in, the frontend's `Unit` (`src/common/util/select-unit.ts`).
public enum RelativeTimeUnit: String, CaseIterable, Hashable, Sendable {
    case second
    case minute
    case hour
    case day
    case week
    case month
    case quarter
    case year
}
