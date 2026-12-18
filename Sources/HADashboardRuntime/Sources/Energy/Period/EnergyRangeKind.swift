import Foundation

/// What shape a stretch has, which decides how the period selector titles it: the frontend's
/// `_simpleRange`. The app formats the title.
public enum EnergyRangeKind: String, CaseIterable, Sendable {
    /// Within one day: "Thu, Dec 18".
    case day
    /// One whole month: "December".
    case month
    /// Three whole months starting in January, April, July or October: "Oct–Dec".
    case quarter
    /// Twelve whole months of one calendar year: "2026".
    case year
    /// Twelve whole months across two years: "Jan–Dec".
    case twelveMonths = "12month"
    /// Any other run of whole months: "Mar–Jun".
    case months
    /// Anything else: "Dec 11–Dec 18".
    case other
}
