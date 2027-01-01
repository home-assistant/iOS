#if !os(macOS)
import Foundation

/// The server's component icons, which give an entity without an icon of its own one for its kind and
/// state. They travel to the watch with the answers its home dashboard is made of, as it can't ask the
/// server for them either (see `WatchHomeDashboardStore`).
public enum WatchHomeDashboardIcons {
    private static let responseKey = "entity_component_icons"

    /// The answers with these icons among them. Without any, what is there stays.
    public static func adding(
        _ icons: EntityComponentIconsMap?,
        to responses: [String: HADashboardValue]
    ) -> [String: HADashboardValue] {
        guard let icons, !icons.isEmpty,
              let data = try? JSONEncoder().encode(icons),
              let object = try? JSONSerialization.jsonObject(with: data) else {
            return responses
        }
        var responses = responses
        responses[responseKey] = HADashboardValue(any: object)
        return responses
    }

    /// The icons among these answers, if any.
    public static func icons(in responses: [String: HADashboardValue]) -> EntityComponentIconsMap? {
        guard let object = responses[responseKey]?.anyValue, JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object) else {
            return nil
        }
        return try? JSONDecoder().decode(EntityComponentIconsMap.self, from: data)
    }
}
#endif
