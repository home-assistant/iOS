import AppIntents
import Foundation
import GRDB
import SFSafeSymbols
import Shared

@available(iOS 18.0, macOS 15.0, *)
struct IntentSwitchEntity: AppEntity, EntityContextRepresentable {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Switch")

    static let defaultQuery = IntentSwitchAppEntityQuery()

    // UniqueID: serverId-entityId
    var id: String
    @Property(title: .init("app_intents.entity.property.entity_id", defaultValue: "Entity ID"))
    var entityId: String
    var serverId: String
    @Property(title: .init("app_intents.entity.property.area", defaultValue: "Area"))
    var areaName: String?
    @Property(title: .init("app_intents.entity.property.device", defaultValue: "Device"))
    var deviceName: String?
    var parentDeviceName: String?
    var contextReach: EntityContextReach = .device
    @Property(title: .init("app_intents.entity.property.floor", defaultValue: "Floor"))
    var floorName: String?
    @Property(title: .init("app_intents.entity.property.name", defaultValue: "Name"))
    var displayString: String
    var iconName: String
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(displayString)",
            subtitle: contextSubtitle.map { LocalizedStringResource(stringLiteral: $0) }
        )
    }

    init(
        id: String,
        entityId: String,
        serverId: String,
        areaName: String? = nil,
        deviceName: String? = nil,
        parentDeviceName: String? = nil,
        contextReach: EntityContextReach = .device,
        floorName: String? = nil,
        displayString: String,
        iconName: String
    ) {
        self.id = id
        self.serverId = serverId
        self.iconName = iconName
        self.entityId = entityId
        self.areaName = areaName
        self.deviceName = deviceName
        self.parentDeviceName = parentDeviceName
        self.contextReach = contextReach
        self.floorName = floorName
        self.displayString = displayString
    }
}

@available(iOS 18.0, macOS 15.0, *)
struct IntentSwitchAppEntityQuery: EntityQuery, EntityStringQuery {
    // The control's configuration reached the Mac in macOS 26, later than this query, which cannot depend
    // on a type newer than itself: on the Mac the list is always grouped by server.
    #if WIDGET_EXTENSION && !os(macOS)
    @IntentParameterDependency<ControlSwitchConfiguration>(\.$server)
    var config
    #endif

    func entities(for identifiers: [String]) async throws -> [IntentSwitchEntity] {
        await getSwitchEntities().flatMap(\.1).filter { identifiers.contains($0.id) }
    }

    func entities(matching string: String) async throws -> IntentItemCollection<IntentSwitchEntity> {
        await collection(for: getSwitchEntities(matching: string))
    }

    func suggestedEntities() async throws -> IntentItemCollection<IntentSwitchEntity> {
        await collection(for: getSwitchEntities())
    }

    /// Scopes the list to the configuration's server (flat list), the default one until another is
    /// picked. Outside the widget extension there is no configuration, so every server's entities are
    /// grouped into sections.
    private func collection(
        for entitiesPerServer: [(Server, [IntentSwitchEntity])]
    ) -> IntentItemCollection<IntentSwitchEntity> {
        #if WIDGET_EXTENSION && !os(macOS)
        if let serverId = IntentServerAppEntity.pickerServerId(selected: config?.server.id) {
            let items = entitiesPerServer.first { $0.0.identifier.rawValue == serverId }?.1 ?? []
            return .init(items: items)
        }
        #endif
        return .init(sections: entitiesPerServer.map { server, items in
            .init(.init(stringLiteral: server.info.name), items: items)
        })
    }

    private func getSwitchEntities(matching string: String? = nil) async -> [(Server, [IntentSwitchEntity])] {
        var switchEntities: [(Server, [IntentSwitchEntity])] = []
        let entities = ControlEntityProvider(domains: [.switch, .inputBoolean]).getEntities(matching: string)

        for (server, values) in entities {
            let deviceContexts = values.deviceContexts(for: server.identifier.rawValue)
            let areasMap = values.areasMap(for: server.identifier.rawValue)
            let floorMap = values.floorNamesMap(for: server.identifier.rawValue)
            switchEntities.append((server, values.map({ entity in
                IntentSwitchEntity(
                    id: entity.id,
                    entityId: entity.entityId,
                    serverId: entity.serverId,
                    areaName: areasMap[entity.entityId]?.name ?? "",
                    deviceName: deviceContexts[entity.entityId]?.deviceName ?? "",
                    parentDeviceName: deviceContexts[entity.entityId]?.parentDeviceName,
                    contextReach: deviceContexts[entity.entityId]?.reach ?? .device,
                    floorName: floorMap[entity.entityId],
                    displayString: entity.name,
                    iconName: entity.icon ?? SFSymbol.lightswitchOnFill.rawValue
                )
            })))
        }

        return switchEntities
    }
}
