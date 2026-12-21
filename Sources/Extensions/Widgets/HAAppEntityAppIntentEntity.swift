import AppIntents
import Foundation
import SFSafeSymbols
import Shared
import WidgetKit

/// Any Home Assistant entity, unfiltered: what the Spotlight index publishes, what a widget or a
/// control is configured with, and what "show entity details" opens.
///
/// No command may take this type as a parameter. The system decides what a tapped Spotlight result
/// does from the intents that accept the indexed entity, so while the on/off and get-state commands
/// shared it, tapping a search result switched the entity off instead of opening it, with nothing in
/// the row to say so. Each spoken command carries its own narrower type — `ControllableEntityAppEntity`,
/// `ReadableEntityAppEntity`, `OpenableEntityAppEntity` — which is also what filters what Siri offers
/// for it. This one stays wide, because search has nothing to filter by.
@available(macOS 13.0, watchOS 9.4, *)
struct HAAppEntityAppIntentEntity: AppEntity, EntityContextRepresentable {
    /// App Intents resolves the type name again for every entity it indexes, so it stays off the
    /// strings table like the title (see `LocalizedStringResource.verbatim`). The metadata extractor
    /// only accepts a literal here, so the table is spelled out. Translating the name one day belongs
    /// in a small table of its own, not in `Localizable.strings`, or every index pass parses that whole
    /// file once per entity.
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: .init("Entity", table: "Verbatim"))

    static let defaultQuery = HAAppEntityAppIntentEntityQuery()

    var id: String
    @Property(title: .init("app_intents.entity.property.entity_id", defaultValue: "Entity ID"))
    var entityId: String
    var serverId: String
    @Property(title: .init("app_intents.entity.property.server", defaultValue: "Server"))
    var serverName: String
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
    /// Whether the server name leads the context line. Only the Spotlight index sets this, and only
    /// when more than one server is configured: its results stand alone, while every picker already
    /// groups entities under a per-server section.
    var includesServerContext: Bool

    /// The domain this belongs to, which is what a picker draws its symbol from.
    ///
    /// Nothing here calls a service: this is what Spotlight publishes, what a widget is configured
    /// with and what "show entity details" opens. The spoken commands each carry their own entity
    /// type — `ControllableEntityAppEntity` and its siblings — which is what keeps a tapped search
    /// result opening the entity rather than switching it.
    var domain: Domain? {
        Domain(entityId: entityId)
    }

    /// The icon is the domain's SF Symbol, not the entity's own Material Design glyph.
    ///
    /// Drawing the glyph here meant rendering an image per row as the list scrolled, which made the
    /// Shortcuts app stutter. A symbol name costs nothing to pass and the system draws it. Spotlight
    /// results still carry the real glyph, where it is rendered once per index pass.
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: .verbatim(displayString),
            subtitle: subtitle.map { .verbatim($0) },
            image: .init(systemName: domain?.sfSymbolName ?? Self.fallbackSymbolName)
        )
    }

    /// A domain the app does not model still gets a row, and an on/off glyph is the least wrong
    /// thing to show for one.
    static let fallbackSymbolName = SFSymbol.powerCircle.rawValue

    /// The `Server • Floor • Area • Device` line shown under the entity name.
    var subtitle: String? {
        guard includesServerContext else {
            return contextSubtitle
        }
        return EntityContextSubtitle.make(
            serverName: serverName,
            floorName: floorName,
            areaName: areaName,
            parentDeviceName: parentDeviceName,
            deviceName: deviceName,
            contextReach: contextReach,
            entityName: displayString,
            entityId: entityId,
            domain: domain
        )
    }

    init(
        id: String,
        entityId: String,
        serverId: String,
        serverName: String,
        areaName: String? = nil,
        deviceName: String? = nil,
        parentDeviceName: String? = nil,
        contextReach: EntityContextReach = .device,
        floorName: String? = nil,
        displayString: String,
        iconName: String,
        includesServerContext: Bool = false
    ) {
        self.id = id
        self.serverId = serverId
        self.iconName = iconName
        self.includesServerContext = includesServerContext
        self.entityId = entityId
        self.serverName = serverName
        self.areaName = areaName
        self.deviceName = deviceName
        self.parentDeviceName = parentDeviceName
        self.contextReach = contextReach
        self.floorName = floorName
        self.displayString = displayString
    }
}

@available(macOS 13.0, watchOS 9.4, *)
struct HAAppEntityAppIntentEntityQuery: EntityQuery, EntityStringQuery {
    /// The most entities one server's list returns. The pickers run in the widget extension, which has
    /// little memory and time to spare, so with thousands of cached entities they showed "Unable to Load".
    private static let limit = 100

    /// Only ever single entities: an area is something to switch, which `ControllableEntityAppEntity`
    /// offers and reads back, not something to index, put in a widget or open the details of.
    ///
    /// Reads just the requested entities, on every server including those hidden from Siri, so a
    /// configured widget or control gets its entity back without loading the whole cache.
    func entities(for identifiers: [String]) async throws -> [HAAppEntityAppIntentEntity] {
        let entitiesByServer = Dictionary(grouping: HAAppEntity.entities(uniqueIds: identifiers), by: \.serverId)
        return Current.servers.all.flatMap { server in
            makeEntities(server: server, values: entitiesByServer[server.identifier.rawValue] ?? [])
        }
    }

    func entities(matching string: String) async throws -> IntentItemCollection<HAAppEntityAppIntentEntity> {
        .init(sections: getEntities(matching: string).map { (key: Server, value: [HAAppEntityAppIntentEntity]) in
            .init(
                .init(stringLiteral: key.info.name),
                items: value
            )
        })
    }

    func suggestedEntities() async throws -> IntentItemCollection<HAAppEntityAppIntentEntity> {
        .init(sections: getEntities().map { (key: Server, value: [HAAppEntityAppIntentEntity]) in
            .init(.init(stringLiteral: key.info.name), items: value)
        })
    }

    /// Each server's entities, at most `limit` of them. A search keeps its best matches, since the
    /// fuzzy search returns them ranked.
    private func getEntities(matching string: String? = nil) -> [(Server, [HAAppEntityAppIntentEntity])] {
        ControlEntityProvider(domains: []).getEntitiesExposedToSiri(matching: string).map { server, values in
            (server, makeEntities(server: server, values: Self.capped(values, matching: string)))
        }
    }

    /// The fuzzy search can rank an entity named exactly like the search below others that also match on
    /// their device and area, so exact names and entity IDs come first and the cap does not drop them.
    private static func capped(_ values: [HAAppEntity], matching string: String?) -> [HAAppEntity] {
        let query = string?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        guard !query.isEmpty else { return Array(values.prefix(limit)) }
        let isExact = { (entity: HAAppEntity) in
            entity.name.lowercased() == query || entity.entityId.lowercased() == query
        }
        return Array((values.filter(isExact) + values.filter { !isExact($0) }).prefix(limit))
    }

    private func makeEntities(server: Server, values: [HAAppEntity]) -> [HAAppEntityAppIntentEntity] {
        guard !values.isEmpty else { return [] }
        let deviceContexts = values.deviceContexts(for: server.identifier.rawValue)
        let areasMap = values.areasMap(for: server.identifier.rawValue)
        let floorMap = values.floorNamesMap(for: server.identifier.rawValue)

        return values.map { entity in
            HAAppEntityAppIntentEntity(
                id: entity.id,
                entityId: entity.entityId,
                serverId: entity.serverId,
                serverName: server.info.name,
                areaName: areasMap[entity.entityId]?.name ?? "",
                deviceName: deviceContexts[entity.entityId]?.deviceName ?? "",
                parentDeviceName: deviceContexts[entity.entityId]?.parentDeviceName,
                contextReach: deviceContexts[entity.entityId]?.reach ?? .device,
                floorName: floorMap[entity.entityId],
                displayString: entity.name,
                iconName: entity.icon ?? SFSymbol.applescriptFill.rawValue
            )
        }
    }
}

@available(macOS 13.0, watchOS 9.4, *)
func makeHAEntityIntentItemCollection(
    entities: [(Server, [HAAppEntity])],
    defaultIconName: String
) -> IntentItemCollection<HAAppEntityAppIntentEntity> {
    .init(sections: entities.map { (server: Server, values: [HAAppEntity]) in
        let areasMap = values.areasMap(for: server.identifier.rawValue)
        let floorMap = values.floorNamesMap(for: server.identifier.rawValue)
        return .init(
            .init(stringLiteral: server.info.name),
            items: values.map { entity in
                HAAppEntityAppIntentEntity(
                    id: entity.id,
                    entityId: entity.entityId,
                    serverId: entity.serverId,
                    serverName: server.info.name,
                    areaName: areasMap[entity.entityId]?.name,
                    floorName: floorMap[entity.entityId],
                    displayString: entity.name,
                    iconName: entity.icon ?? defaultIconName
                )
            }
        )
    })
}
