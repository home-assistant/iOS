import Foundation

/// What a vacuum is doing, as its state says.
enum VacuumState: String, CaseIterable {
    case cleaning
    case returning
    case paused
    case docked
    case error
    case idle
    case unknown

    /// - Parameter state: the state as the server sends it. One this app does not know is `unknown`.
    init(state: String) {
        self = VacuumState(rawValue: state) ?? .unknown
    }
}
