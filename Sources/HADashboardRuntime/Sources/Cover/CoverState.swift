/// The states of a cover its controls depend on.
public enum CoverState: String, CaseIterable {
    case open
    case closed
    case opening
    case closing
    case unknown
    case unavailable
}
