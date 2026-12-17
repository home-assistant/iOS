import Foundation

/// A port of the timer helpers in the frontend's `src/data/timer.ts` that decide what a timer
/// reads as.
public enum TimerDisplay {
    /// The seconds left on a timer entity as of the host's current time, or `nil` for a timer
    /// without a `remaining` attribute.
    ///
    /// A timer that is not running has what its `remaining` attribute says. A running one has the
    /// time until its `finishes_at`, and never less than nothing.
    public static func timerTimeRemaining(_ stateObj: DisplayEntity, host: HostEnvironment = .current) -> Double? {
        timer(stateObj, stateDisplay: "", host: host).timeRemaining(now: host.now())
    }

    /// What the frontend shows for a timer: the time left as a clock, with the state in brackets
    /// when paused, or the state alone when the timer is idle or has run out.
    ///
    /// - Parameters:
    ///   - formatEntityState: The state of the entity in words.
    ///   - stateObj: The timer entity.
    ///   - timeRemaining: The seconds left, from ``timerTimeRemaining(_:host:)``.
    public static func computeDisplayTimer(
        _ formatEntityState: (DisplayEntity) -> String,
        _ stateObj: DisplayEntity,
        _ timeRemaining: Double?
    ) -> String {
        displayTimer(state: stateObj.state, stateDisplay: { formatEntityState(stateObj) }, timeRemaining: timeRemaining)
    }

    /// The timer of an entity as the values that decide its text.
    static func timer(_ stateObj: DisplayEntity, stateDisplay: String, host: HostEnvironment) -> StateContentTimer {
        let remaining = JSValue(stateObj.attributes[EntityAttributeName.remaining.rawValue])
        let finishesAt = stateObj.attributes[EntityAttributeName.finishesAt.rawValue] as? String
        return StateContentTimer(
            state: stateObj.state,
            remaining: remaining.isTruthy ? DurationConversion.durationToSeconds(remaining.string) : nil,
            finishesAt: finishesAt.flatMap { JSDate.parse($0, localTimeZone: host.timeZone) },
            stateDisplay: stateDisplay
        )
    }

    static func displayTimer(state: String, stateDisplay: () -> String, timeRemaining: Double?) -> String {
        if state == KnownEntityState.idle.rawValue || timeRemaining == 0 {
            return stateDisplay()
        }

        // Not a number counts as nothing left, as it does for JavaScript's `||`.
        let seconds = timeRemaining.flatMap { $0.isNaN ? nil : $0 } ?? 0
        var display = DurationConversion.secondsToDuration(seconds) ?? "0"

        if state == KnownEntityState.paused.rawValue {
            display = "\(display) (\(stateDisplay()))"
        }

        return display
    }
}
