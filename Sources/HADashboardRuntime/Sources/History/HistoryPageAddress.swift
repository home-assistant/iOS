import Foundation

/// What the history and logbook pages are asked to show, as their address says it: the frontend
/// writes the entities and the stretch of time into the query, `/history?entity_id=a,b&start_date=…`,
/// which is how the details' "Show more" opens them on one entity.
public struct HistoryPageAddress: Equatable, Sendable {
    /// What to show: the entities, devices, areas, floors and labels picked.
    public var target: HistoryTarget
    public var start: Date?
    public var end: Date?

    public init(target: HistoryTarget = HistoryTarget(), start: Date? = nil, end: Date? = nil) {
        self.target = target
        self.start = start
        self.end = end
    }

    /// The page on some entities, as an entity's details open it.
    public init(entityIds: [String], start: Date? = nil, end: Date? = nil) {
        self.init(target: HistoryTarget(entityIds: entityIds), start: start, end: end)
    }

    /// Reads the query of a page's address. What it does not name is left out.
    public init(address: String?) {
        let items = address.flatMap { URLComponents(string: $0)?.queryItems } ?? []
        func value(_ name: QueryName) -> String? {
            items.first { $0.name == name.rawValue }?.value.flatMap { $0.isEmpty ? nil : $0 }
        }
        func list(_ name: QueryName) -> [String] {
            value(name)?.split(separator: ",").map { String($0) } ?? []
        }
        self.init(
            target: HistoryTarget(
                entityIds: list(.entityId),
                deviceIds: list(.deviceId),
                areaIds: list(.areaId),
                floorIds: list(.floorId),
                labelIds: list(.labelId)
            ),
            start: value(.startDate).flatMap(Self.date(from:)),
            end: value(.endDate).flatMap(Self.date(from:))
        )
    }

    /// The stretch the page shows: the one asked for, or the frontend's default, from the hour
    /// before this one to two hours after it. A stretch with only a start runs to now.
    public func interval(now: Date, calendar: Calendar) -> DateInterval {
        guard let start else {
            return Self.defaultInterval(now: now, calendar: calendar)
        }
        let end = end ?? now
        return DateInterval(start: start, end: max(start, end))
    }

    /// The frontend's history and logbook panels open on three hours around now: from the start
    /// of the hour before this one to the end of the next one.
    public static func defaultInterval(now: Date, calendar: Calendar) -> DateInterval {
        let hour = calendar.dateInterval(of: .hour, for: now)?.start ?? now
        let start = calendar.date(byAdding: .hour, value: -1, to: hour) ?? hour
        let end = calendar.date(byAdding: .hour, value: 2, to: hour) ?? hour
        return DateInterval(start: start, end: end)
    }

    /// The page's address with this in its query, as the frontend writes it.
    public func address(panel: HistoryPanel) -> String {
        var components = URLComponents()
        components.path = "/\(panel.rawValue)"
        var items: [URLQueryItem] = []
        // In the frontend's order.
        for (name, ids) in [
            (QueryName.entityId, target.entityIds), (.labelId, target.labelIds), (.floorId, target.floorIds),
            (.areaId, target.areaIds), (.deviceId, target.deviceIds),
        ] where !ids.isEmpty {
            items.append(URLQueryItem(name: name.rawValue, value: ids.joined(separator: ",")))
        }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let start {
            items.append(URLQueryItem(name: QueryName.startDate.rawValue, value: formatter.string(from: start)))
        }
        if let end {
            items.append(URLQueryItem(name: QueryName.endDate.rawValue, value: formatter.string(from: end)))
        }
        components.queryItems = items.isEmpty ? nil : items
        return components.string ?? components.path
    }

    private static func date(from text: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: text)
    }

    /// The names of the query's items, as the frontend writes them.
    private enum QueryName: String {
        case entityId = "entity_id"
        case labelId = "label_id"
        case floorId = "floor_id"
        case areaId = "area_id"
        case deviceId = "device_id"
        case startDate = "start_date"
        case endDate = "end_date"
    }
}
