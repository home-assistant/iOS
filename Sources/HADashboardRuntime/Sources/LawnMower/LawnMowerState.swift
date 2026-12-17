/// What a lawn mower is doing: the frontend's `LawnMowerEntityState`, and the state of one that
/// cannot be reached.
public enum LawnMowerState: String, CaseIterable {
    case paused
    case mowing
    case returning
    case docked
    case idle
    case error
    case unavailable
}
