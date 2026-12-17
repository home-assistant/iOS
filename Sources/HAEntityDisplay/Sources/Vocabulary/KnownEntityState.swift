import Foundation

/// The states the ported code compares against. Every other state is whatever the entity says.
public enum KnownEntityState: String, CaseIterable, Hashable, Sendable {
    /// The entity cannot be reached (`UNAVAILABLE` in `src/data/entity/entity.ts`).
    case unavailable
    /// The entity has no state yet (`UNKNOWN`).
    case unknown
    case on
    case off
    /// A timer that is not running.
    case idle
    /// A timer that is counting down.
    case active
    /// A timer that was stopped part way.
    case paused
}
