import Foundation

/// The durations `Intl.DurationFormat` refuses with a `RangeError`.
///
/// The frontend relies on it: a duration sensor whose value cannot be split into whole fields of
/// one sign, such as a negative fraction of an hour, is written as a plain number with its unit.
public enum DurationFormatError: Error, Hashable, Sendable {
    /// A field that is not a whole number, or fields of both signs.
    case invalidDuration
}
