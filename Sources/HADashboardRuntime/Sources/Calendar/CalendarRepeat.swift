import Foundation

/// How an event repeats, as far as the editor lets it be chosen: every so many days, weeks,
/// months or years (`ha-recurrence-rule-editor`'s frequency and interval). An event read with a
/// rule this does not cover keeps its rule unless it is changed.
public struct CalendarRepeat: Equatable, Sendable {
    public let frequency: CalendarRepeatFrequency
    public let interval: Int

    public init(frequency: CalendarRepeatFrequency, interval: Int = 1) {
        self.frequency = frequency
        self.interval = max(interval, 1)
    }

    /// Reads the frequency and interval of an `RRULE`; `nil` without a frequency this knows.
    public init?(rrule: String?) {
        guard let rrule else {
            return nil
        }
        var parts: [String: String] = [:]
        for part in rrule.replacingOccurrences(of: "RRULE:", with: "").split(separator: ";") {
            let pair = part.split(separator: "=", maxSplits: 1).map(String.init)
            if pair.count == 2 {
                parts[pair[0].uppercased()] = pair[1]
            }
        }
        guard let frequency = parts["FREQ"].flatMap(CalendarRepeatFrequency.init(rawValue:)) else {
            return nil
        }
        self.init(frequency: frequency, interval: parts["INTERVAL"].flatMap(Int.init) ?? 1)
    }

    /// Whether a rule says more than its frequency and interval (days of the week, an end).
    public static func isRicher(_ rrule: String) -> Bool {
        rrule.replacingOccurrences(of: "RRULE:", with: "").split(separator: ";").contains { part in
            !part.hasPrefix("FREQ=") && !part.hasPrefix("INTERVAL=")
        }
    }

    /// The rule the server is sent.
    public var rrule: String {
        interval > 1 ? "FREQ=\(frequency.rawValue);INTERVAL=\(interval)" : "FREQ=\(frequency.rawValue)"
    }
}
