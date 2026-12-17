import Foundation

/// The variant of a ``TimestampRenderingType``, the `style` of the frontend's
/// `TimestampRenderingFormat`.
///
/// What it means depends on the type: a `short` date or date and time is numeric, a `long` time has
/// seconds, and for relative and total times it is the length of the words ("5 min. ago").
public enum TimestampRenderingStyle: String, CaseIterable, Hashable, Sendable {
    case short
    case long
}
