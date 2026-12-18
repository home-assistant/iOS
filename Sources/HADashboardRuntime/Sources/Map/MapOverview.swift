import Foundation
import HAKit

/// The lists of the map dashboard's overview drawer (`hui-map-overview`): the people, the
/// devices that say where they are, and the active zones, each in the frontend's order.
public enum MapOverview {
    /// The rows of a tab.
    ///
    /// - Parameter userId: the user looking, whose person comes first as "Me".
    public static func rows(
        _ tab: MapOverviewTab,
        entities: some Sequence<HAEntity>,
        presenter: DashboardEntityPresenter,
        hiddenEntityIds: Set<String> = [],
        userId: String?
    ) -> [MapOverviewRow] {
        let entities = Array(entities).filter { !hiddenEntityIds.contains($0.entityId) }
        let byId = Dictionary(entities.map { ($0.entityId, $0) }, uniquingKeysWith: { first, _ in first })
        func byName(_ rows: [MapOverviewRow]) -> [MapOverviewRow] {
            rows.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        }
        switch tab {
        case .people:
            let rows = entities.filter { Domain(entityId: $0.entityId) == .person }.map { entity in
                row(
                    entity,
                    presenter: presenter,
                    isMe: userId != nil
                        && entity.attributes.dictionary["user_id"] as? String == userId,
                    isLocated: MapRules.location(of: entity, states: byId) != nil
                )
            }
            return rows.sorted { lhs, rhs in
                if lhs.isMe != rhs.isMe { return lhs.isMe }
                if lhs.isLocated != rhs.isLocated { return lhs.isLocated }
                return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
            }
        case .devices:
            return byName(entities.filter {
                Domain(entityId: $0.entityId) == .deviceTracker && MapRules.location(of: $0, states: byId) != nil
            }.map { row($0, presenter: presenter, isMe: false, isLocated: true) })
        case .zones:
            let zones = entities.filter { entity in
                let attributes = entity.attributes.dictionary
                return Domain(entityId: entity.entityId) == .zone && attributes["passive"] as? Bool != true
                    && MapRules.number(attributes["latitude"]) != nil && MapRules.number(attributes["longitude"]) != nil
            }.map { entity in
                let name = presenter.name(entityId: entity.entityId, entity: entity)
                return MapOverviewRow(
                    entityId: entity.entityId,
                    name: name,
                    initials: MapRules.initials(of: name, count: 2),
                    stateText: entity.state,
                    lastUpdated: entity.lastUpdated,
                    peopleCount: Int(entity.state) ?? 0,
                    color: MapRules.zoneColor(entity.entityId, isPassive: false),
                    icon: entity.attributes.dictionary["icon"] as? String
                )
            }
            return zones.sorted { lhs, rhs in
                if (lhs.entityId == MapRules.homeZone) != (rhs.entityId == MapRules.homeZone) {
                    return lhs.entityId == MapRules.homeZone
                }
                return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
            }
        }
    }

    /// The tabs that have rows, in order.
    public static func tabs(
        entities: some Sequence<HAEntity>,
        presenter: DashboardEntityPresenter,
        hiddenEntityIds: Set<String> = []
    ) -> [MapOverviewTab] {
        let entities = Array(entities)
        return MapOverviewTab.allCases.filter {
            !rows($0, entities: entities, presenter: presenter, hiddenEntityIds: hiddenEntityIds, userId: nil).isEmpty
        }
    }

    private static func row(
        _ entity: HAEntity,
        presenter: DashboardEntityPresenter,
        isMe: Bool,
        isLocated: Bool
    ) -> MapOverviewRow {
        let name = presenter.name(entityId: entity.entityId, entity: entity)
        return MapOverviewRow(
            entityId: entity.entityId,
            name: name,
            isMe: isMe,
            isLocated: isLocated,
            initials: LogbookCause.initials(of: name),
            stateText: presenter.stateText(entity),
            lastUpdated: entity.lastUpdated
        )
    }
}
