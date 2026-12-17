import Foundation

/// One piece of what a tile, badge or row says about an entity. The frontend's `state-display`
/// element joins the pieces with ``StateContent/separator``.
///
/// Most pieces are text that only changes when the entity does. The two that the frontend renders
/// as live elements carry their values instead, so a renderer can keep them ticking.
public enum StateContentPiece: Hashable, Sendable {
    /// Text that stays as it is until the entity changes.
    case text(String)
    /// A moment in time, which may read relative to now.
    case timestamp(StateContentTimestamp)
    /// The time left on a timer, which counts down while the timer runs.
    case timerRemaining(StateContentTimer)

    /// Whether the text of the piece changes as time passes without the entity changing.
    public var changesOverTime: Bool {
        switch self {
        case .text: return false
        case let .timestamp(timestamp): return timestamp.date != nil && timestamp.format.type.isInterval
        case let .timerRemaining(timer): return timer.isRunning
        }
    }
}
