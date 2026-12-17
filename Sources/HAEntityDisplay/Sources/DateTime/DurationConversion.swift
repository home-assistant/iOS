import Foundation

/// A port of the frontend's `src/common/datetime/seconds_to_duration.ts` and
/// `duration_to_seconds.ts`: between a number of seconds and a clock such as `1:02:03`.
public enum DurationConversion {
    /// A number of seconds as a clock with its largest part leading: `1:02:03`, `2:03`, `4`.
    /// `nil` for less than a second.
    public static func secondsToDuration(_ seconds: Double) -> String? {
        let hours = (seconds / 3600).rounded(.down)
        let minutes = (seconds.truncatingRemainder(dividingBy: 3600) / 60).rounded(.down)
        let rest = seconds.truncatingRemainder(dividingBy: 3600).truncatingRemainder(dividingBy: 60).rounded(.down)

        if hours > 0 {
            return "\(JSNumber.string(from: hours)):\(leftPad(minutes)):\(leftPad(rest))"
        }
        if minutes > 0 {
            return "\(JSNumber.string(from: minutes)):\(leftPad(rest))"
        }
        if rest > 0 {
            return JSNumber.string(from: rest)
        }
        return nil
    }

    /// The seconds in a clock of hours, minutes and seconds such as `1:02:03`. Not a number when
    /// the text has fewer than three parts or a part is not a number, as in JavaScript.
    public static func durationToSeconds(_ duration: String) -> Double {
        let parts = duration.split(separator: ":", omittingEmptySubsequences: false)
            .map { JSNumber.number(from: String($0)) }
        guard parts.count >= 3 else {
            return .nan
        }
        return parts[0] * 3600 + parts[1] * 60 + parts[2]
    }

    /// The seconds in a duration given as fields.
    public static func durationDataToSeconds(_ duration: DurationData) -> Double {
        (duration.days ?? 0) * 86400 +
            (duration.hours ?? 0) * 3600 +
            (duration.minutes ?? 0) * 60 +
            (duration.seconds ?? 0) +
            (duration.milliseconds ?? 0) / 1000
    }

    private static func leftPad(_ num: Double) -> String {
        num < 10 ? "0\(JSNumber.string(from: num))" : JSNumber.string(from: num)
    }
}
