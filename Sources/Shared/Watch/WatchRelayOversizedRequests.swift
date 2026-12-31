import Foundation

final class WatchRelayOversizedRequests: @unchecked Sendable {
    static let shared = WatchRelayOversizedRequests()
    static let memoryInterval: TimeInterval = 600

    private let lock = NSLock()
    private var forgetDates: [String: Date] = [:]

    func contains(_ payload: WatchHTTPRequestPayload, at now: Date = Current.date()) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        let key = Self.key(for: payload)
        guard let forgetDate = forgetDates[key] else { return false }
        guard now < forgetDate else {
            forgetDates[key] = nil
            return false
        }
        return true
    }

    func insert(_ payload: WatchHTTPRequestPayload, at now: Date = Current.date()) {
        lock.lock()
        defer { lock.unlock() }
        forgetDates = forgetDates.filter { now < $0.value }
        forgetDates[Self.key(for: payload)] = now.addingTimeInterval(Self.memoryInterval)
    }

    private static func key(for payload: WatchHTTPRequestPayload) -> String {
        [
            payload.serverId,
            payload.method.uppercased(),
            payload.url.absoluteString,
            payload.stateEntityIds.map { "digest " + $0.sorted().joined(separator: ",") } ?? "",
        ].joined(separator: " ")
    }
}
