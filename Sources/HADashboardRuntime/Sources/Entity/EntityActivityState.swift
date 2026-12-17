/// The states the frontend tells apart when it decides whether an entity is active.
public enum EntityActivityState: String, CaseIterable {
    case unavailable
    case unknown
    case on
    case off
    case disarmed
    case idle
    case closed
    case notHome = "not_home"
    case docked
    case paused
    case locked
    case standby
    case problem
    case home
    case open
    case active
    /// A list of timers with none running: its state is how many are.
    case noTimers = "0"
    case streaming
    case recording
}
