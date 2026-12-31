import Foundation

public struct WatchRefreshPacer {
    public static let tolerance: TimeInterval = 0.5

    public let interval: TimeInterval
    public let retryInterval: TimeInterval
    public let abandonInterval: TimeInterval
    public private(set) var lastSuccess: Date?
    public private(set) var hasFailed = false

    private var latestRequest = 0
    private var requestInFlight: Int?
    private var appliedRequest = 0
    private var lastStart: Date?

    public init(interval: TimeInterval, retryInterval: TimeInterval, abandonInterval: TimeInterval) {
        self.interval = interval
        self.retryInterval = retryInterval
        self.abandonInterval = abandonInterval
    }

    public func isInFlight(at now: Date) -> Bool {
        guard requestInFlight != nil, let lastStart else { return false }
        return now.timeIntervalSince(lastStart) < abandonInterval
    }

    public func isDue(at now: Date) -> Bool {
        guard !isInFlight(at: now) else { return false }
        guard let lastStart else { return true }
        let wait = hasFailed ? retryInterval : interval
        return now.timeIntervalSince(lastStart) + Self.tolerance >= wait
    }

    public mutating func begin(at now: Date, isForced: Bool = false) -> Int? {
        guard isForced ? !isInFlight(at: now) : isDue(at: now) else { return nil }
        latestRequest += 1
        requestInFlight = latestRequest
        lastStart = now
        return latestRequest
    }

    public mutating func finish(_ request: Int, succeeded: Bool, at now: Date) -> Bool {
        if requestInFlight == request {
            requestInFlight = nil
        }
        guard request > appliedRequest else { return false }
        guard succeeded else {
            if request == latestRequest {
                hasFailed = true
            }
            return false
        }
        appliedRequest = request
        hasFailed = false
        lastSuccess = now
        return true
    }
}
