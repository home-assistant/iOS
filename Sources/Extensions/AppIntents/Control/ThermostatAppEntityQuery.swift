import AppIntents
import Foundation
import SFSafeSymbols
import Shared

@available(macOS 13.0, watchOS 9.4, *)
struct ThermostatAppEntityQuery: EntityQuery, EntityStringQuery {
    func entities(for identifiers: [String]) async throws -> [ThermostatAppEntity] {
        entities().flatMap(\.1).filter { identifiers.contains($0.id) }
    }

    func entities(matching string: String) async throws -> IntentItemCollection<ThermostatAppEntity> {
        collection(for: entities(matching: string))
    }

    func suggestedEntities() async throws -> IntentItemCollection<ThermostatAppEntity> {
        collection(for: entities())
    }

    private func collection(
        for entitiesPerServer: [(Server, [ThermostatAppEntity])]
    ) -> IntentItemCollection<ThermostatAppEntity> {
        .init(sections: entitiesPerServer.map { server, items in
            .init(.init(stringLiteral: server.info.name), items: items)
        })
    }

    private func entities(matching string: String? = nil) -> [(Server, [ThermostatAppEntity])] {
        let byServer = ControlEntityProvider(domains: [.climate]).getEntitiesExposedToSiri(matching: string)
        let rank = Dictionary(
            uniqueKeysWithValues: ServerPriority.ordered(byServer.map(\.0)).enumerated()
                .map { ($0.element.identifier, $0.offset) }
        )
        return byServer.sorted { rank[$0.0.identifier] ?? .max < rank[$1.0.identifier] ?? .max }
            .map { server, allValues in
                let values = allValues.userFacingInAreas(serverId: server.identifier.rawValue)
                let deviceContexts = values.deviceContexts(for: server.identifier.rawValue)
                let areasMap = values.areasMap(for: server.identifier.rawValue)
                let floorMap = values.floorNamesMap(for: server.identifier.rawValue)
                return (server, values.map { entity in
                    ThermostatAppEntity(
                        id: entity.id,
                        entityId: entity.entityId,
                        serverId: entity.serverId,
                        serverName: server.info.name,
                        areaName: areasMap[entity.entityId]?.name,
                        deviceName: deviceContexts[entity.entityId]?.deviceName,
                        parentDeviceName: deviceContexts[entity.entityId]?.parentDeviceName,
                        contextReach: deviceContexts[entity.entityId]?.reach ?? .device,
                        floorName: floorMap[entity.entityId],
                        displayString: entity.name,
                        iconName: entity.icon ?? SFSymbol.thermometer.rawValue
                    )
                })
            }
    }
}

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
extension ThermostatAppEntityQuery: EnumerableEntityQuery {
    // periphery:ignore - App Intents reads it when the app is built, no code does
    static let findIntentDescription: IntentDescription? = IntentDescription(.init(
        "app_intents.find.thermostat.description",
        defaultValue: "Finds your thermostats by name, area, device, floor or server"
    ))

    func allEntities() async throws -> IntentItemCollection<ThermostatAppEntity> {
        try await suggestedEntities()
    }
}
