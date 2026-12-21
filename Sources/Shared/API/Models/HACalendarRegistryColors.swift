import Foundation
import HAKit

/// The colors set on calendar entities in Home Assistant, keyed by entity id, decoded from
/// `config/entity_registry/get_entries`. Only calendars whose color the app can draw are present.
public struct HACalendarRegistryColors: HADataDecodable, Equatable {
    public let colors: [String: String]

    public init(colors: [String: String]) {
        self.colors = colors
    }

    public init(data: HAData) throws {
        guard case let .dictionary(entries) = data else {
            self.init(colors: [:])
            return
        }
        self.init(entries: entries)
    }

    public init(entries: [String: Any]) {
        self.init(colors: entries.compactMapValues { entry in
            let options = (entry as? [String: Any])?["options"] as? [String: Any]
            let calendarOptions = options?["calendar"] as? [String: Any]
            return HACalendar.color(registryValue: calendarOptions?["color"] as? String)
        })
    }
}
