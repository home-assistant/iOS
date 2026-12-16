import Foundation
import HADashboardKit

public extension [EntityFilter] {
    /// The entities any of the filters matches, each once, grouped by the filter that matched
    /// first: the frontend's `findEntities`.
    func find(among entityIds: [String], in hass: HomeAssistantSnapshot) -> [String] {
        var seen: Set<String> = []
        var results: [String] = []
        for filter in self {
            for entityId in entityIds where !seen.contains(entityId) && filter.matches(entityId, in: hass) {
                seen.insert(entityId)
                results.append(entityId)
            }
        }
        return results
    }

    /// The same over every entity of the server, minus the ones the user hid: the frontend's
    /// `findFilteredEntities`.
    func find(in hass: HomeAssistantSnapshot, excluding hidden: [String] = []) -> [String] {
        let found = find(among: hass.entityIds, in: hass)
        guard !hidden.isEmpty else {
            return found
        }
        let hidden = Set(hidden)
        return found.filter { !hidden.contains($0) }
    }
}
