import Foundation

/// How long the words of a relative time are, `Intl.RelativeTimeFormatStyle`.
public enum RelativeTimeStyle: String, CaseIterable, Hashable, Sendable {
    /// "in 5 minutes"
    case long
    /// "in 5 min."
    case short
    /// "in 5min"
    case narrow
}
