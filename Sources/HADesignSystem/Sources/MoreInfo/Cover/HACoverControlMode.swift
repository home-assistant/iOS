#if !os(watchOS)
/// What of a cover a control works: where it is along its travel, or how far its slats are
/// turned. The frontend's `CoverControlMode`.
public enum HACoverControlMode: String, CaseIterable, Sendable {
    case position
    case tilt
}
#endif
