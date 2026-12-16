import Foundation
import HADashboardKit

/// Works out what each home summary card says: a port of `hui-home-summary-card`'s
/// `_computeSummaryState`.
///
/// Which entities a summary counts depends on the registries, so it is settled once per snapshot.
/// Their states change all the time, so they are asked for when a card is drawn.
public struct HomeSummaryCalculator: Sendable {
    private let hass: HomeAssistantSnapshot
    private let entitiesBySummary: [HomeSummary: [String]]
    private let batteryChargingEntityByDevice: [String: String]

    private static let lowBatteryThreshold = 20.0
    private static let countedSummaries: [HomeSummary] = [.light, .security, .mediaPlayers, .maintenance, .persons]

    public init(hass: HomeAssistantSnapshot) {
        self.hass = hass
        var entitiesBySummary: [HomeSummary: [String]] = [:]
        let entityIds = hass.entityIds
        for summary in Self.countedSummaries {
            entitiesBySummary[summary] = summary.filters.find(among: entityIds, in: hass)
        }
        self.entitiesBySummary = entitiesBySummary

        var charging: [String: String] = [:]
        for entityId in entityIds where hass.states[entityId]?.deviceClass == "battery_charging" {
            if let deviceId = hass.entities[entityId]?.deviceId, charging[deviceId] == nil {
                charging[deviceId] = entityId
            }
        }
        self.batteryChargingEntityByDevice = charging
    }

    /// - Parameter state: the current state of an entity, `nil` when there is no such entity.
    public func status(
        of card: HADashboardHomeSummaryCard,
        state: (_ entityId: String) -> String?
    ) -> HomeSummaryStatus {
        let hidden = Set(card.hiddenEntities)
        func entities(_ summary: HomeSummary) -> [String] {
            (entitiesBySummary[summary] ?? []).filter { !hidden.contains($0) }
        }

        switch card.summary {
        case .light:
            let lights = Self.withoutGroupsOfListedMembers(entities(.light), hass: hass)
            return .lights(on: lights.filter { state($0) == "on" }.count)
        case .climate:
            let values = hass.areas
                .compactMap(\.temperatureEntityId)
                .filter { !$0.isEmpty && !hidden.contains($0) }
                .compactMap { state($0).flatMap(Double.init) }
                .filter(\.isFinite)
            guard let lowest = values.min(), let highest = values.max() else {
                return .none
            }
            return .temperatureRange(min: lowest, max: highest)
        case .alerts:
            return .alerts(active: card.alertEntities.filter { $0.isActive(state: state($0.entity)) }.count)
        case .security:
            let security = entities(.security)
            let locks = security.filter { DashboardEntityState.domain(of: $0) == "lock" }
            let alarms = security.filter { DashboardEntityState.domain(of: $0) == "alarm_control_panel" }
            let warnings = card.alertEntities.filter { alert in
                alert.resolvedSeverity(in: hass) == .warning && alert.isActive(state: state(alert.entity))
            }
            return .security(
                warnings: warnings.count,
                unlockedLocks: locks.filter { ["unlocked", "jammed", "open"].contains(state($0) ?? "") }.count,
                disarmedAlarms: alarms.filter { state($0) == "disarmed" }.count,
                hasLocksOrAlarms: !locks.isEmpty || !alarms.isEmpty
            )
        case .mediaPlayers:
            return .mediaPlayers(
                playing: (entitiesBySummary[.mediaPlayers] ?? []).filter { state($0) == "playing" }
                    .count
            )
        case .maintenance:
            let batteries = hass.energyPreferences?.homeBatteryStateOfChargeEntities ?? []
            let maintenance = entities(.maintenance).filter {
                !Self.isExcludedFromMaintenance($0, hass: hass, homeBatteries: batteries)
            }
            return .maintenance(
                lowBatteries: maintenance.filter { isLowBattery($0, state: state) }.count,
                problems: maintenance.filter { hass.states[$0]?.deviceClass == "problem" && state($0) == "on" }.count,
                unavailable: maintenance.filter { state($0) == "unavailable" }.count
            )
        case .persons:
            return .persons(home: (entitiesBySummary[.persons] ?? []).filter { state($0) == "home" }.count)
        case .energy, .unknown:
            return .none
        }
    }

    /// Whether the maintenance summary leaves an entity out: a home battery runs low in normal use,
    /// and people charge their own phones. The frontend's `isExcludedFromMaintenance`.
    static func isExcludedFromMaintenance(
        _ entityId: String,
        hass: HomeAssistantSnapshot,
        homeBatteries: Set<String>
    ) -> Bool {
        homeBatteries.contains(entityId) || hass.entities[entityId]?.platform == "mobile_app"
    }

    /// The frontend's `filterLowBatteryEntities`, for one entity.
    private func isLowBattery(_ entityId: String, state: (String) -> String?) -> Bool {
        let current = state(entityId) ?? ""
        if DashboardEntityState.domain(of: entityId) == "binary_sensor" {
            return current == "on" && hass.states[entityId]?.deviceClass == "battery"
        }
        guard let level = Double(current), level <= Self.lowBatteryThreshold else {
            return false
        }
        // A battery that is charging is on its way back up.
        guard let deviceId = hass.entities[entityId]?.deviceId,
              let chargingEntity = batteryChargingEntityByDevice[deviceId] else {
            return true
        }
        return state(chargingEntity) != "on"
    }

    /// Drops the groups that have a member in the list, so a group and its bulbs are not counted
    /// twice. A group with no listed member stays. The frontend's `filterGroupsWithListedMembers`.
    private static func withoutGroupsOfListedMembers(_ entityIds: [String], hass: HomeAssistantSnapshot) -> [String] {
        let listed = Set(entityIds)
        func members(of entityId: String) -> [String]? {
            hass.states[entityId]?.attributes["entity_id"]?.arrayValue?.compactMap(\.stringValue)
        }
        return entityIds.filter { groupId in
            guard members(of: groupId) != nil else {
                return true
            }
            var seen: Set<String> = [groupId]
            var queue = [groupId]
            while !queue.isEmpty {
                for memberId in members(of: queue.removeFirst()) ?? [] where !seen.contains(memberId) {
                    if listed.contains(memberId) {
                        return false
                    }
                    seen.insert(memberId)
                    queue.append(memberId)
                }
            }
            return true
        }
    }
}
