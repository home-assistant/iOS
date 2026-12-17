#if !os(watchOS)
/// What a finger on a cover's drawing is doing: the frontend's `CoverDrag`.
public struct HACoverDrag: Equatable, Sendable {
    /// What letting go does to a cover that only opens and closes.
    public enum Action: String, Sendable {
        case open
        case close
    }

    /// A drag on a cover that cannot be set to a value: it opens or closes on release, once the
    /// finger has gone half of the way.
    public struct Swipe: Equatable, Sendable {
        public let action: Action
        public let passedHalfway: Bool
    }

    /// Where the handle is, from 0 to 100.
    public let value: Double
    /// Set for a cover that only opens and closes.
    public let swipe: Swipe?
}
#endif
