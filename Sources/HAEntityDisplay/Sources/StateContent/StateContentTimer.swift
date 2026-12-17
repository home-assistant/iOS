import Foundation

/// The time left on a timer among the pieces of a state content, which the frontend renders with
/// its `ha-timer-remaining-time` element.
///
/// While the timer runs the text counts down, and the frontend rewrites it every second. A
/// renderer that wants the same keeps this value and asks for its text again while ``isRunning``.
public struct StateContentTimer: Hashable, Sendable {
    /// The state of the timer entity.
    public var state: String
    /// The seconds in the timer's `remaining` attribute, or `nil` when it has none. Not a number
    /// when the attribute is not a clock of hours, minutes and seconds.
    public var remaining: Double?
    /// The moment a running timer ends, from its `finishes_at` attribute.
    public var finishesAt: Date?
    /// The state of the timer in words ("Idle", "Paused"), shown when it is not running.
    public var stateDisplay: String

    public init(state: String, remaining: Double?, finishesAt: Date?, stateDisplay: String) {
        self.state = state
        self.remaining = remaining
        self.finishesAt = finishesAt
        self.stateDisplay = stateDisplay
    }

    /// Whether the timer is counting down, so that its text changes every second.
    public var isRunning: Bool {
        state == KnownEntityState.active.rawValue
    }

    /// The seconds left at a given moment, the frontend's `timerTimeRemaining`
    /// (`src/data/timer.ts`). `nil` for a timer without a `remaining` attribute.
    public func timeRemaining(now: Date) -> Double? {
        guard let remaining else {
            return nil
        }
        guard isRunning else {
            return remaining
        }
        // A running timer without a readable end has no number of seconds left.
        guard let finishesAt else {
            return .nan
        }
        return max(finishesAt.timeIntervalSince(now), 0)
    }

    /// What the frontend shows for the timer at a given moment, its `computeDisplayTimer`: the
    /// time left as a clock, with the state in brackets when paused, or the state alone when the
    /// timer is idle or has run out.
    public func text(now: Date) -> String {
        TimerDisplay.displayTimer(
            state: state,
            stateDisplay: { stateDisplay },
            timeRemaining: timeRemaining(now: now)
        )
    }
}
