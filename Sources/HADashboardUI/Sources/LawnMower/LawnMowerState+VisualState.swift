extension LawnMowerState {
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
