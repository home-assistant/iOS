/// What a lawn mower is doing: the frontend's `LawnMowerEntityState`, and the state of one that
/// cannot be reached.
enum LawnMowerState: String, CaseIterable {
    case paused
    case mowing
    case returning
    case docked
    case idle
    case error
    case unavailable

    /// How the mower is drawn in this state.
    var visualState: HARobotVisualState {
        switch self {
        case .mowing: .active
        case .returning: .returning
        case .paused: .paused
        case .docked: .docked
        case .error: .error
        case .idle, .unavailable: .idle
        }
    }
}
