
/// The states that mean the same thing to a control, grouped.
public extension Domain.State {
    /// The entity cannot be read: the server does not know its state, or cannot reach it.
    static let unreadable: Set<Domain.State> = [.unavailable, .unknown]
    /// A lock that is locked or on its way there.
    static let locked: Set<Domain.State> = [.locked, .locking]
    /// A lock that is not holding: unlocked, open, or on its way to either.
    static let unlocked: Set<Domain.State> = [.unlocked, .unlocking, .open, .opening]
    /// A player with nothing to control: off, or not readable.
    static let notPlaying: Set<Domain.State> = [.off, .unavailable, .unknown]
}

public extension Set<Domain.State> {
    /// Whether a state, as the server sends it, is one of these. A missing state is not.
    func contains(state: String?) -> Bool {
        state.flatMap(Domain.State.init(rawValue:)).map(contains) ?? false
    }
}
