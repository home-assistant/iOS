import Foundation

/// What a vacuum is doing, as its state says.
public enum VacuumState: String, CaseIterable {
    case cleaning
    case returning
    case paused
    case docked
    case error
    case idle
    /// What an older vacuum without states says while it runs, and while it does not.
    case on
    case off
    case unavailable
    case unknown

    /// - Parameter state: the state as the server sends it. One this app does not know is `unknown`.
    public init(state: String) {
        self = VacuumState(rawValue: state) ?? .unknown
    }
}
