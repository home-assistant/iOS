@testable import HomeAssistant

import AppIntents
import Foundation
import GRDB
import HADesignSystemKit
import SFSafeSymbols
@testable import Shared
import SharedTesting
import Testing
import WidgetKit

/// The pickers and values behind the Control Center "open" controls, the page, icon, sensor, action
/// and camera pickers, and the item sizes each widget family is configured with.
///
/// `.isolatedEnvironment`: the database and servers the pickers read are installed per test.
@Suite(.isolatedEnvironment)
struct WidgetEntityPickersTests {
    // MARK: - Pages

    @Test func thePagePickerListsEachServersPanels() async throws {
        let servers = FakeServerManager()
        let home = servers.add(identifier: .init(rawValue: "home"), serverInfo: .fake())
        Current.servers = servers
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            try AppPanel(serverId: "home", title: "Energy", path: "energy", component: "energy", showInSidebar: true)
                .insert(db)
            try AppPanel(
                serverId: "home",
                icon: "mdi:map",
                title: "Map",
                path: "map",
                component: "map",
                showInSidebar: true
            )
            .insert(db)
        }
        Current.database = { database }
        let query = PageAppEntityQuery()

        let suggested = try await query.suggestedEntities()
        #expect(suggested.sections.flatMap(\.items).count == 2)
        let matching = try await query.entities(matching: "ENER")
        #expect(matching.sections.flatMap(\.items).map(\.value.panel.title) == ["Energy"])
        let byId = try await query.entities(for: [PageAppEntity.makeId(serverId: "home", panelPath: "map")])
        #expect(byId.map(\.panel.path) == ["map"])
        #expect(byId.first?.serverId == home.identifier.rawValue)
        #expect(!String(describing: byId[0].displayRepresentation.title).isEmpty)
    }

    @available(iOS 18, *)
    @Test func openingAPageNeedsAServer() async throws {
        Current.servers = FakeServerManager()
        let intent = OpenPageAppIntent()
        intent.page = nil
        _ = try await intent.perform()
        intent.page = PageAppEntity(
            id: "x",
            panel: .init(icon: nil, title: "Map", path: "map", component: "map", showInSidebar: true),
            serverId: "gone"
        )
        _ = try await intent.perform()
    }

    // MARK: - Control values

    /// Each "open" control shows its configured target, or a placeholder until one is picked.
    @available(iOS 18, *)
    @Test func openControlsShowTheirTargetOrAPlaceholder() async throws {
        let entity = HAAppEntityAppIntentEntity(
            id: "s-camera.door",
            entityId: "camera.door",
            serverId: "s",
            serverName: "Home",
            displayString: "Door",
            iconName: "camera"
        )
        let icon = SFSymbolEntity(id: "video")

        let cameraConfiguration = ControlOpenCameraConfiguration()
        let cameraProvider = ControlOpenCameraValueProvider()
        #expect(cameraProvider.placeholder(for: cameraConfiguration).entity.entityId.isEmpty)
        cameraConfiguration.entity = entity
        cameraConfiguration.icon = icon
        cameraConfiguration.displayText = "Front door"
        let camera = try await cameraProvider.currentValue(configuration: cameraConfiguration)
        #expect(camera.entity.entityId == "camera.door")
        #expect(cameraProvider.previewValue(configuration: cameraConfiguration).displayText == "Front door")

        let entityConfiguration = ControlOpenEntityConfiguration()
        let entityProvider = ControlOpenEntityValueProvider()
        #expect(entityProvider.previewValue(configuration: entityConfiguration).icon.id == "rectangle.and.paperclip")
        entityConfiguration.entity = entity
        entityConfiguration.icon = icon
        let opened = try await entityProvider.currentValue(configuration: entityConfiguration)
        #expect(opened.entity.entityId == "camera.door")
        #expect(entityProvider.placeholder(for: entityConfiguration).icon.id == "video")

        let pageConfiguration = ControlOpenPageConfiguration()
        let pageProvider = ControlOpenPageValueProvider()
        #expect(pageProvider.placeholder(for: pageConfiguration).page.panel.path.isEmpty)
        pageConfiguration.page = PageAppEntity(
            id: "s-map",
            panel: .init(icon: nil, title: "Map", path: "map", component: "map", showInSidebar: true),
            serverId: "s"
        )
        pageConfiguration.icon = icon
        let page = try await pageProvider.currentValue(configuration: pageConfiguration)
        #expect(page.page.panel.path == "map")
        #expect(pageProvider.previewValue(configuration: pageConfiguration).icon.id == "video")
    }

    // MARK: - Icons

    @Test func theIconPickerSearchesTheSymbols() async throws {
        let query = IntentSFSymbolAppEntityQuery()
        let suggested = try await query.suggestedEntities()
        #expect(suggested.sections.flatMap(\.items).count == 100)
        let all = try await query.entities(for: [])
        #expect(all.count == 100)
        let picked = try await query.entities(for: ["lightbulb", "not.a.symbol"])
        #expect(picked.map(\.id) == ["lightbulb"])
        let matching = try await query.entities(matching: "LIGHTBULB")
        #expect(matching.sections.flatMap(\.items).map(\.value.id).contains("lightbulb"))
        #expect(!String(describing: picked[0].displayRepresentation.title).isEmpty)
    }

    /// A search used to return every match (thousands for "a") from the memory-limited widget extension.
    /// It is capped, with names that start with the search first so the cap keeps the best matches.
    @Test func theIconSearchIsCappedAndPutsPrefixMatchesFirst() async throws {
        let query = IntentSFSymbolAppEntityQuery()
        let broad = try await query.entities(matching: "a").sections.flatMap(\.items).map(\.value.id)
        #expect(broad.count == 100)
        let cars = try await query.entities(matching: "car").sections.flatMap(\.items).map(\.value.id)
        #expect(cars.count == 100)
        #expect(cars.allSatisfy { $0.hasPrefix("car") })
        let garage = try await query.entities(matching: "garage").sections.flatMap(\.items).map(\.value.id)
        #expect(garage.contains("door.garage.closed"))
    }

    // MARK: - Sensors and entities

    @available(iOS 17, *)
    @Test func theSensorPickerListsSensorsPerServer() async throws {
        let servers = FakeServerManager()
        _ = servers.add(identifier: .init(rawValue: "home"), serverInfo: .fake())
        Current.servers = servers
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            try HAAppEntity(
                id: "home-sensor.power",
                entityId: "sensor.power",
                serverId: "home",
                domain: "sensor",
                name: "Power",
                icon: nil,
                rawDeviceClass: nil
            ).insert(db)
        }
        Current.database = { database }
        let query = IntentSensorsAppEntityQuery()

        let suggested = try await query.suggestedEntities()
        #expect(suggested.sections.flatMap(\.items).map(\.value.entityId) == ["sensor.power"])
        let byId = try await query.entities(for: ["home-sensor.power"])
        #expect(byId.map(\.displayString) == ["Power"])
        _ = byId.first?.displayRepresentation
        let defaultResult = await query.defaultResult()
        #expect(defaultResult?.entityId == "sensor.power")

        let collection = makeHAEntityIntentItemCollection(
            entities: [(servers.all[0], [HAAppEntity(
                id: "home-light.a",
                entityId: "light.a",
                serverId: "home",
                domain: "light",
                name: "A",
                icon: nil,
                rawDeviceClass: nil
            )])],
            defaultIconName: "lightbulb"
        )
        let item = try #require(collection.sections.first?.items.first?.value)
        #expect(item.iconName == "lightbulb")
        _ = item.displayRepresentation
    }

    /// With thousands of cached entities the entity picker showed "Unable to Load", because every list
    /// it returned held the whole cache. Each server's list is capped, a search keeps its best match,
    /// and a stored entity is still found wherever it sits in the cache.
    @Test func theEntityPickerIsCappedPerServerAndStillResolvesStoredEntities() async throws {
        let servers = FakeServerManager()
        _ = servers.add(identifier: .init(rawValue: "home"), serverInfo: .fake())
        _ = servers.add(identifier: .init(rawValue: "cabin"), serverInfo: .fake())
        Current.servers = servers
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            for index in 0 ..< 250 {
                try HAAppEntity(
                    id: "home-sensor.beacon_\(index)",
                    entityId: "sensor.beacon_\(index)",
                    serverId: "home",
                    domain: "sensor",
                    name: "Beacon \(index)",
                    icon: nil,
                    rawDeviceClass: nil
                ).insert(db)
            }
            let lights = [("home", "light.kitchen", "Kitchen"), ("cabin", "light.porch", "Porch")]
            for (serverId, entityId, name) in lights {
                try HAAppEntity(
                    id: "\(serverId)-\(entityId)",
                    entityId: entityId,
                    serverId: serverId,
                    domain: "light",
                    name: name,
                    icon: nil,
                    rawDeviceClass: nil
                ).insert(db)
            }
        }
        Current.database = { database }
        let query = HAAppEntityAppIntentEntityQuery()

        let suggested = try await query.suggestedEntities().sections.flatMap(\.items).map(\.value)
        #expect(suggested.filter { $0.serverId == "home" }.count == 100)
        #expect(suggested.filter { $0.serverId == "cabin" }.map(\.entityId) == ["light.porch"])

        let beacons = try await query.entities(matching: "beacon").sections.flatMap(\.items)
        #expect(beacons.count == 100)
        let kitchen = try await query.entities(matching: "kitchen").sections.flatMap(\.items).map(\.value.entityId)
        #expect(kitchen.first == "light.kitchen")

        let stored = try await query.entities(for: ["home-sensor.beacon_249", "cabin-light.porch", "home-sensor.gone"])
        #expect(Set(stored.map(\.id)) == ["home-sensor.beacon_249", "cabin-light.porch"])
        #expect(stored.first { $0.id == "home-sensor.beacon_249" }?.displayString == "Beacon 249")
    }

    /// The fuzzy search can rank an entity named exactly like the search below others that also match on
    /// their device and area, so with more of those than the cap, the exact name fell out of the results.
    @Test func anEntityNamedLikeTheSearchIsKeptUnderTheCap() async throws {
        let servers = FakeServerManager()
        _ = servers.add(identifier: .init(rawValue: "home"), serverInfo: .fake())
        Current.servers = servers
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            try AppDeviceRegistry.makeTest(
                areaId: "kitchen",
                deviceId: "kitchen_hub",
                serverId: "home",
                name: "Kitchen",
                nextNamePart: "area"
            ).insert(db)
            var kitchenLights = Set<String>()
            for index in 0 ..< 150 {
                let entityId = "light.kitchen_light_\(index)"
                kitchenLights.insert(entityId)
                try EntityRegistryListForDisplay.Entity(
                    serverId: "home",
                    entityId: entityId,
                    deviceId: "kitchen_hub",
                    nextNamePart: "device"
                ).insert(db)
                try HAAppEntity(
                    id: "home-\(entityId)",
                    entityId: entityId,
                    serverId: "home",
                    domain: "light",
                    name: "Kitchen light \(index)",
                    icon: nil,
                    rawDeviceClass: nil
                ).insert(db)
            }
            try HAAppEntity(
                id: "home-sensor.counter",
                entityId: "sensor.counter",
                serverId: "home",
                domain: "sensor",
                name: "Kitchen",
                icon: nil,
                rawDeviceClass: nil
            ).insert(db)
            try AppArea(
                id: "home-kitchen",
                serverId: "home",
                areaId: "kitchen",
                name: "Kitchen",
                aliases: [],
                picture: nil,
                icon: nil,
                sortOrder: nil,
                entities: kitchenLights
            ).insert(db)
        }
        Current.database = { database }

        let results = try await HAAppEntityAppIntentEntityQuery().entities(matching: "kitchen")
            .sections.flatMap(\.items).map(\.value.entityId)
        #expect(results.count == 100)
        #expect(results.contains("sensor.counter"))
        #expect(results.first == "sensor.counter")
    }

    /// The camera control offers each server's cameras, with the video symbol where a camera has no
    /// icon of its own.
    @available(iOS 18, *)
    @Test func theCameraControlOffersOnlyCameras() async throws {
        let servers = FakeServerManager()
        _ = servers.add(identifier: .init(rawValue: "home"), serverInfo: .fake())
        Current.servers = servers
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            for (entityId, domain) in [("camera.porch", "camera"), ("light.porch", "light")] {
                try HAAppEntity(
                    id: "home-\(entityId)",
                    entityId: entityId,
                    serverId: "home",
                    domain: domain,
                    name: "Porch",
                    icon: nil,
                    rawDeviceClass: nil
                ).insert(db)
            }
        }
        Current.database = { database }

        let results = try await CameraEntityOptionsProvider().results()
        let cameras = results.sections.flatMap(\.items).map(\.value)
        #expect(cameras.map(\.entityId) == ["camera.porch"])
        #expect(cameras.first?.iconName == SFSymbol.video.rawValue)
    }

    /// Once the template widgets have a server, the script picker lists that server's scripts alone.
    /// Without one, every server's scripts are offered. A server hidden from Siri offers none, as before.
    @available(iOS 17, *)
    @Test func theWidgetScriptPickerListsThePickedServersScripts() async throws {
        let servers = FakeServerManager()
        let home = servers.add(identifier: .init(rawValue: "home"), serverInfo: .fake())
        _ = servers.add(identifier: .init(rawValue: "office"), serverInfo: .fake())
        _ = servers.add(identifier: .init(rawValue: "cabin"), serverInfo: .fake())
        Current.servers = servers
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            for (serverId, entityId) in [
                ("home", "script.night"),
                ("office", "script.lunch"),
                ("office", "light.desk"),
                ("cabin", "script.fire"),
            ] {
                try HAAppEntity(
                    id: "\(serverId)-\(entityId)",
                    entityId: entityId,
                    serverId: serverId,
                    domain: Domain(entityId: entityId)?.rawValue ?? "",
                    name: entityId,
                    icon: nil,
                    rawDeviceClass: nil
                ).insert(db)
            }
            try SiriServerExposure(serverId: "cabin", isExposed: false).insert(db)
        }
        Current.database = { database }

        let homeScripts = IntentScriptAppEntityQuery.scripts(serverId: home.identifier.rawValue)
        #expect(homeScripts.sections.count == 1)
        #expect(homeScripts.sections.flatMap(\.items).map(\.value.entityId) == ["script.night"])
        let officeScripts = IntentScriptAppEntityQuery.scripts(serverId: "office")
        #expect(officeScripts.sections.flatMap(\.items).map(\.value.entityId) == ["script.lunch"])
        #expect(IntentScriptAppEntityQuery.scripts(serverId: "cabin").sections.flatMap(\.items).isEmpty)
        #expect(IntentScriptAppEntityQuery.scripts(serverId: "gone").sections.flatMap(\.items).isEmpty)

        let everyServer = IntentScriptAppEntityQuery.scripts(serverId: nil)
        #expect(everyServer.sections.count == 2)
        #expect(Set(everyServer.sections.flatMap(\.items).map(\.value.id)) == [
            "home-script.night",
            "office-script.lunch",
        ])

        // Only the template source picks a server, the default one until another is picked.
        #expect(WidgetContentSourceAppEnum.scriptsServerId(source: .template, selectedServerId: nil) == "home")
        #expect(WidgetContentSourceAppEnum.scriptsServerId(source: .template, selectedServerId: "office") == "office")
        #expect(WidgetContentSourceAppEnum.scriptsServerId(source: .entity, selectedServerId: "office") == nil)
        #expect(WidgetContentSourceAppEnum.scriptsServerId(source: nil, selectedServerId: "office") == nil)

        // Without a configuration to depend on, the source is the default, entity, so every server's.
        let details = try await WidgetDetailsScriptOptionsProvider().results()
        let gauge = try await WidgetGaugeScriptOptionsProvider().results()
        #expect(details.sections.flatMap(\.items).count == 2)
        #expect(gauge.sections.flatMap(\.items).count == 2)
    }

    @Test func entitiesDescribeWhereTheyLive() {
        let withServer = HAAppEntityAppIntentEntity(
            id: "home-light.a",
            entityId: "light.a",
            serverId: "home",
            serverName: "Home",
            areaName: "Kitchen",
            floorName: "Ground",
            displayString: "Ceiling",
            iconName: "lightbulb",
            includesServerContext: true
        )
        #expect(withServer.subtitle?.isEmpty == false)
        _ = withServer.displayRepresentation

        let unknownDomain = HAAppEntityAppIntentEntity(
            id: "home-future.a",
            entityId: "future.a",
            serverId: "home",
            serverName: "Home",
            displayString: "Future",
            iconName: ""
        )
        _ = unknownDomain.displayRepresentation
        #expect(HAAppEntityAppIntentEntity.fallbackSymbolName == "power.circle")
    }

    // MARK: - Actions and cameras

    /// Without the server the shortcut picked there is nothing to list, but a stored identifier
    /// still resolves so a saved shortcut keeps working.
    @available(iOS 17, *)
    @Test func actionAndCameraPickersResolveStoredIdentifiers() async throws {
        let actions = IntentActionEntityQuery()
        let suggestedActions = try await actions.suggestedEntities()
        #expect(suggestedActions.sections.isEmpty)
        let matchingActions = try await actions.entities(matching: "light")
        #expect(matchingActions.sections.isEmpty)
        let storedActions = try await actions.entities(for: ["home::light.turn_on", "broken"])
        #expect(storedActions.map(\.actionId) == ["light.turn_on"])

        let cameras = IntentCameraEntityQuery()
        let suggestedCameras = try await cameras.suggestedEntities()
        #expect(suggestedCameras.sections.isEmpty)
        let matchingCameras = try await cameras.entities(matching: "door")
        #expect(matchingCameras.sections.isEmpty)
        let storedCameras = try await cameras.entities(for: ["home::camera.door", "broken"])
        #expect(storedCameras.map(\.entityId) == ["camera.door"])
        _ = storedCameras.first?.displayRepresentation

        let described = IntentActionEntity(serverId: "home", definition: IntentActionDefinition(
            domain: "light",
            service: "turn_on",
            name: "Turn on",
            actionDescription: "Turns lights on",
            icon: "mdi:lightbulb-on",
            supportsResponse: true
        ))
        #expect(described.id == "home::light.turn_on")
        #expect(described.supportsResponse)
        _ = described.displayRepresentation
        let plain = IntentActionEntity(serverId: "home", definition: IntentActionDefinition(
            domain: "script",
            service: "run",
            name: nil,
            actionDescription: nil
        ))
        _ = plain.displayRepresentation
    }

    // MARK: - Family sizes

    @available(iOS 17, *)
    @Test func everyFamilyHasItsSizes() {
        let families: [WidgetFamily] = [
            .systemSmall, .systemMedium, .systemLarge, .systemExtraLarge,
            .accessoryCircular, .accessoryRectangular, .accessoryInline,
        ]
        for family in families {
            _ = WidgetFamilySizes.intentCollectionSize(for: family)
            #expect(WidgetFamilySizes.todoListSize(for: family) >= 0)
            #expect(WidgetFamilySizes.compactSizeBreakpoint(for: family) >= 0)
            #expect(WidgetFamilySizes.compressedBreakpoint(for: family) >= 0)
            #expect(WidgetFamilySizes.calendarSize(for: family) >= 0)
        }
    }

    /// The tile grid's layout questions are answered by the design system's tile layout, so a
    /// widget and the previews of it agree on columns, size and rows.
    @available(iOS 17, *)
    @Test func theTileGridFollowsTheDesignSystemLayout() {
        let models = (0 ..< 5).map { index in
            WidgetBasicViewModel(
                id: "tile-\(index)",
                title: "Tile \(index)",
                subtitle: nil,
                interactionType: .widgetURL(AppConstants.deeplinkURL),
                icon: .lightbulbIcon
            )
        }
        for family in [WidgetFamily.systemSmall, .systemMedium, .systemLarge] {
            #expect(
                WidgetFamilySizes.columns(family: family, modelCount: models.count)
                    == WidgetTileLayout.columns(family: family, modelCount: models.count)
            )
            #expect(
                WidgetFamilySizes.sizeStyle(family: family, modelsCount: models.count, rowsCount: 3)
                    == WidgetTileLayout.sizeStyle(family: family, modelsCount: models.count, rowsCount: 3)
            )
        }
        let rows = Array(WidgetFamilySizes.rows(count: 2, models: models)).map { $0.map(\.id) }
        #expect(rows == [["tile-0", "tile-1"], ["tile-2", "tile-3"], ["tile-4"]])
    }
}
