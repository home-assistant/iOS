import Foundation

/// What a script's details say and offer: the rules of the frontend's `more-info-script`.
public struct ScriptRules: Equatable, Sendable {
    /// What a script is doing, as its details say it in large.
    public enum Activity: Equatable, Sendable {
        case idle
        case running
        /// Several runs at once, of a script that allows it.
        case runningParallel(count: Int)
    }

    /// How many runs of the script are going or waiting.
    public let current: Int
    public let mode: String?
    public let lastTriggered: Date?

    /// - Parameter attributes: the script's state attributes.
    public init(attributes: [String: Any]) {
        self.current = (attributes["current"] as? NSNumber)?.intValue ?? 0
        self.mode = attributes["mode"] as? String
        self.lastTriggered = (attributes["last_triggered"] as? String).flatMap(WeatherPresentation.date(from:))
    }

    private var isQueued: Bool { mode == "queued" }
    private var isParallel: Bool { mode == "parallel" }

    public var activity: Activity {
        guard current > 0 else {
            return .idle
        }
        return isParallel && current > 1 ? .runningParallel(count: current) : .running
    }

    /// How many runs wait behind the one that is going, for a script that queues them.
    public var queued: Int? {
        isQueued && current > 1 ? current - 1 : nil
    }

    public var canCancel: Bool {
        current > 0
    }

    /// Whether cancelling stops more than one run, which the button then says.
    public var cancelsAll: Bool {
        (isQueued || isParallel) && current > 1
    }
}
