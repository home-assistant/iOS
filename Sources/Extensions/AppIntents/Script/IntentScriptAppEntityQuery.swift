import AppIntents
import SFSafeSymbols
import Shared

@available(macOS 13.0, watchOS 9.4, *)
struct IntentScriptAppEntityQuery: EntityQuery, EntityStringQuery {
    func entities(for identifiers: [String]) async throws -> [IntentScriptEntity] {
        Self.scriptEntities().flatMap(\.1).filter { identifiers.contains($0.id) }
    }

    func entities(matching string: String) async throws -> IntentItemCollection<IntentScriptEntity> {
        let scriptsPerServer = Self.scriptEntities()

        return .init(sections: scriptsPerServer.map { (key: Server, value: [IntentScriptEntity]) in
            .init(
                .init(stringLiteral: key.info.name),
                items: value.filter { $0.displayString.lowercased().contains(string.lowercased()) }
            )
        })
    }

    func suggestedEntities() async throws -> IntentItemCollection<IntentScriptEntity> {
        let scriptsPerServer = Self.scriptEntities()

        return .init(sections: scriptsPerServer.map { (key: Server, value: [IntentScriptEntity]) in
            .init(.init(stringLiteral: key.info.name), items: value)
        })
    }

    /// The scripts a widget can run once a server is picked: that server's alone, as a flat list.
    /// Without one (no server picked yet) every server's scripts are offered, grouped under its name.
    static func scripts(serverId: String?) -> IntentItemCollection<IntentScriptEntity> {
        let scriptsPerServer = scriptEntities()
        if let serverId {
            return .init(items: scriptsPerServer.first { $0.0.identifier.rawValue == serverId }?.1 ?? [])
        }
        return .init(sections: scriptsPerServer.map { server, items in
            .init(.init(stringLiteral: server.info.name), items: items)
        })
    }

    /// Scripts are read from the local entity mirror, which both iOS and watchOS keep in GRDB, so
    /// this needs no server round trip on either platform.
    private static func scriptEntities(matching string: String? = nil) -> [(Server, [IntentScriptEntity])] {
        var scriptEntities: [(Server, [IntentScriptEntity])] = []
        let entities = ControlEntityProvider(domains: [.script]).getEntitiesExposedToSiri(matching: string)

        for (server, values) in entities {
            let deviceContexts = values.deviceContexts(for: server.identifier.rawValue)
            let areasMap = values.areasMap(for: server.identifier.rawValue)
            let floorMap = values.floorNamesMap(for: server.identifier.rawValue)
            scriptEntities.append((server, values.map({ entity in
                IntentScriptEntity(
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
                    iconName: entity.icon ?? SFSymbol.applescriptFill.rawValue
                )
            })))
        }

        return scriptEntities
    }
}

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
extension IntentScriptAppEntityQuery: EnumerableEntityQuery {
    // periphery:ignore - App Intents reads it when the app is built, no code does
    static let findIntentDescription: IntentDescription? = IntentDescription(.init(
        "app_intents.find.script.description",
        defaultValue: "Finds your scripts by name, area, device, floor or server"
    ))

    func allEntities() async throws -> IntentItemCollection<IntentScriptEntity> {
        try await suggestedEntities()
    }
}
