import Foundation

/// An entity's states over the last day, as the server's history gives them.
public struct WatchEntityHistory: Equatable {
    public struct Entry: Equatable {
        public var state: String
        public var date: Date

        public init(state: String, date: Date) {
            self.state = state
            self.date = date
        }
    }

    public var entries: [Entry]
    public var start: Date
    public var end: Date

    public init(entries: [Entry], start: Date, end: Date) {
        self.entries = entries
        self.start = start
        self.end = end
    }

    /// How far back a screen looks.
    public static let span: TimeInterval = 24 * 60 * 60

    /// Reads the body of `GET /api/history/period/<start>?filter_entity_id=…&minimal_response&no_attributes`:
    /// a list with one list of states for the entity. Throws when it is not that.
    public init(data: Data, start: Date, end: Date) throws {
        guard let lists = try JSONSerialization.jsonObject(with: data) as? [[[String: Any]]] else {
            throw CocoaError(.coderReadCorrupt)
        }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let plain = ISO8601DateFormatter()
        self.start = start
        self.end = end
        self.entries = (lists.first ?? []).compactMap { item in
            guard let state = item["state"] as? String, let changed = item["last_changed"] as? String,
                  let date = formatter.date(from: changed) ?? plain.date(from: changed) else { return nil }
            return Entry(state: state, date: date)
        }
    }

    /// The query of the request above.
    public static func queryItems(entityId: String, end: Date) -> [URLQueryItem] {
        [
            URLQueryItem(name: "filter_entity_id", value: entityId),
            URLQueryItem(name: "end_time", value: ISO8601DateFormatter().string(from: end)),
            URLQueryItem(name: "minimal_response", value: nil),
            URLQueryItem(name: "no_attributes", value: nil),
        ]
    }

    /// The numeric states spread over a number of equal slots, each the mean of what fell in it and,
    /// for an empty slot, the value before it. Empty when fewer than two states are numbers.
    public func series(slots: Int = 24) -> [Double] {
        let points = entries.compactMap { entry in Double(entry.state).map { (entry.date, $0) } }
        guard points.count > 1, slots > 0, end > start else { return [] }
        let width = end.timeIntervalSince(start) / Double(slots)
        var result: [Double] = []
        var last = points[0].1
        for slot in 0 ..< slots {
            let from = start.addingTimeInterval(Double(slot) * width)
            let values = points.filter { $0.0 >= from && $0.0 < from.addingTimeInterval(width) }.map(\.1)
            if !values.isEmpty {
                last = values.reduce(0, +) / Double(values.count)
            }
            result.append(last)
        }
        return result
    }

    /// How much a counter that only grows (energy, water) rose in each slot.
    public func increases(slots: Int = 24) -> [Double] {
        let levels = series(slots: slots)
        guard let first = levels.first else { return [] }
        var previous = first
        return levels.map { level in
            defer { previous = level }
            // A counter that was reset starts again from zero.
            return level >= previous ? level - previous : level
        }
    }

    /// When the entity was in one of the given states, as 0...1 ranges of the span.
    public func periods(in states: Set<String>) -> [ClosedRange<Double>] {
        guard end > start else { return [] }
        let length = end.timeIntervalSince(start)
        var result: [ClosedRange<Double>] = []
        for (index, entry) in entries.enumerated() where states.contains(entry.state) {
            let until = index + 1 < entries.count ? entries[index + 1].date : end
            let from = min(max(entry.date.timeIntervalSince(start) / length, 0), 1)
            let to = min(max(until.timeIntervalSince(start) / length, 0), 1)
            if to >= from {
                result.append(from ... to)
            }
        }
        return result
    }
}
