import Foundation

/// What a group of the updates page gathers.
public enum UpdateGroupKind: Equatable, Sendable {
    /// Home Assistant Core, its Operating System and its Supervisor.
    case system
    /// The apps (add-ons) the Supervisor runs.
    case apps
    /// One integration's updates, by its domain.
    case integration(domain: String)
}
