import Foundation
import HAEntityDisplay

/// How much of a timer is left and how its details say it: the frontend's `data/timer.ts`.
public enum TimerRules {
    /// The seconds a timer has left, `nil` for one that is not counting: `timerTimeRemaining`.
    /// An active timer is read off the moment it ends, a paused one off what it kept.
    public static func remaining(state: String, attributes: [String: Any], now: Date) -> TimeInterval? {
        guard let kept = attributes["remaining"] as? String, !kept.isEmpty else {
            return nil
        }
        if state == "active", let finishes = (attributes["finishes_at"] as? String)
            .flatMap(WeatherPresentation.date(from:)) {
            return max(finishes.timeIntervalSince(now), 0)
        }
        let seconds = DurationConversion.durationToSeconds(kept)
        return seconds.isNaN ? nil : seconds
    }

    /// What the timer's details say in large: the time left as a clock, with the state beside it
    /// while the timer is paused, or just the state when nothing is left to count:
    /// `computeDisplayTimer`.
    public static func display(state: String, stateText: String, remaining: TimeInterval?) -> String {
        if state == "idle" || remaining == 0 {
            return stateText
        }
        let clock = DurationConversion.secondsToDuration(remaining ?? 0) ?? "0"
        return state == "paused" ? "\(clock) (\(stateText))" : clock
    }

    /// The seconds a timer is set to run for: its `duration` attribute, a clock like `0:30:00`.
    public static func duration(attributes: [String: Any]) -> Int? {
        guard let text = attributes["duration"] as? String else {
            return nil
        }
        let seconds = DurationConversion.durationToSeconds(text)
        return seconds.isNaN ? nil : Int(seconds)
    }

    /// A number of seconds as `timer.start` takes a duration: `H:MM:SS`.
    public static func durationText(seconds: Int) -> String {
        let total = max(seconds, 0)
        return String(format: "%d:%02d:%02d", total / 3600, total % 3600 / 60, total % 60)
    }
}
