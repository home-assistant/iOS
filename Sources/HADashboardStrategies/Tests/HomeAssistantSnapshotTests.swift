import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The `hass` the strategies read: read from the server's replies, and where it places an entity.
struct HomeAssistantSnapshotTests {
    // MARK: - Reading the registries

    @Test func areasAreReadInTheUsersOrder() {
        let areas = DashboardArea.list(from: [
            [
                "area_id": "kitchen",
                "name": "Kitchen",
                "icon": "mdi:stove",
                "floor_id": "ground",
                "picture": "/api/image/kitchen",
                "temperature_entity_id": "sensor.kitchen_temperature",
                "humidity_entity_id": "sensor.kitchen_humidity",
            ],
            ["area_id": "hall"],
            ["name": "No id"],
        ])
        #expect(areas == [
            DashboardArea(
                areaId: "kitchen",
                name: "Kitchen",
                icon: "mdi:stove",
                floorId: "ground",
                picture: "/api/image/kitchen",
                temperatureEntityId: "sensor.kitchen_temperature",
                humidityEntityId: "sensor.kitchen_humidity"
            ),
            // An area without a name is named by its id.
            DashboardArea(areaId: "hall", name: "hall"),
        ])
    }

    @Test func floorsAreReadInTheUsersOrder() {
        let floors = DashboardFloor.list(from: [
            ["floor_id": "ground", "name": "Ground", "level": 0],
            ["floor_id": "loft", "icon": "mdi:home-roof"],
            ["name": "No id"],
        ])
        #expect(floors == [
            DashboardFloor(floorId: "ground", name: "Ground", level: 0),
            DashboardFloor(floorId: "loft", name: "loft", icon: "mdi:home-roof"),
        ])
    }

    @Test func devicesAreRead() {
        let devices = DashboardDevice.list(from: [
            [
                "id": "abc",
                "name": "Hue bridge",
                "name_by_user": "Bridge",
                "area_id": "hall",
                "parent_device_id": "hub",
                "entry_type": .null,
            ],
            ["id": "forecast", "name": "Forecast", "entry_type": "service"],
            ["name": "No id"],
        ])
        #expect(devices == [
            DashboardDevice(
                id: "abc",
                name: "Hue bridge",
                nameByUser: "Bridge",
                areaId: "hall",
                parentDeviceId: "hub"
            ),
            DashboardDevice(id: "forecast", name: "Forecast", isService: true),
        ])
    }

    @Test func theEntityDisplayListIsReadFromItsAbbreviatedKeys() {
        let entries = DashboardEntityRegistryEntry.list(fromDisplayList: [
            "entity_categories": ["0": "config", "1": "diagnostic"],
            "entities": [
                [
                    "ei": "sensor.printer_status",
                    "di": "printer",
                    "ai": "office",
                    "pl": "ipp",
                    "ec": 1,
                    "hb": true,
                    "lb": ["office", "paper"],
                    "en": "Status",
                    "hn": true,
                    "ic": "mdi:printer",
                    "dp": 2,
                    "tk": "printer_status",
                ],
                ["ei": "light.porch"],
                ["di": "no entity id"],
            ],
        ])
        #expect(entries == [
            DashboardEntityRegistryEntry(
                entityId: "sensor.printer_status",
                deviceId: "printer",
                areaId: "office",
                platform: "ipp",
                entityCategory: "diagnostic",
                isHidden: true,
                labels: ["office", "paper"],
                name: "Status",
                hasEntityName: true,
                icon: "mdi:printer",
                displayPrecision: 2,
                translationKey: "printer_status"
            ),
            DashboardEntityRegistryEntry(entityId: "light.porch"),
        ])
    }

    @Test func energyPreferencesAnswerTheTwoQuestionsTheStrategiesAsk() {
        let preferences = DashboardEnergyPreferences(value: [
            "energy_sources": [
                ["type": "grid", "stat_energy_from": "sensor.grid_import"],
                ["type": "battery", "stat_soc": "sensor.home_battery_soc"],
                ["type": "battery", "stat_soc": ""],
                ["type": "solar", "stat_energy_from": "sensor.solar"],
            ],
        ])
        #expect(preferences == DashboardEnergyPreferences(
            hasGridConsumption: true,
            homeBatteryStateOfChargeEntities: ["sensor.home_battery_soc"]
        ))
        let gridWithoutConsumption = DashboardEnergyPreferences(value: [
            "energy_sources": [["type": "grid", "stat_energy_from": ""]],
        ])
        #expect(!gridWithoutConsumption.hasGridConsumption)
        #expect(DashboardEnergyPreferences(value: .null) == DashboardEnergyPreferences())
    }

    // MARK: - Names and icons

    @Test func aDeviceIsNamedByTheUserElseByItself() {
        #expect(DashboardDevice(id: "a", name: "Pixel", nameByUser: "Bruno's phone").displayName == "Bruno's phone")
        #expect(DashboardDevice(id: "a", name: "Pixel", nameByUser: "").displayName == "Pixel")
        #expect(DashboardDevice(id: "a", name: "  Pixel  ").displayName == "Pixel")
        #expect(DashboardDevice(id: "a", name: "   ").displayName == nil)
        #expect(DashboardDevice(id: "a").displayName == nil)
    }

    @Test(arguments: [
        (0, "mdi:home-floor-0"),
        (1, "mdi:home-floor-1"),
        (2, "mdi:home-floor-2"),
        (3, "mdi:home-floor-3"),
        (-1, "mdi:home-floor-negative-1"),
        (4, "mdi:home"),
        (-2, "mdi:home"),
    ])
    func aFloorWithoutAnIconHasTheOneOfItsLevel(level: Int, icon: String) {
        #expect(DashboardFloor(floorId: "f", name: "F", level: level).displayIcon == icon)
    }

    @Test func aFloorsOwnIconWins() {
        #expect(DashboardFloor(floorId: "f", name: "F", icon: "mdi:stairs", level: 1).displayIcon == "mdi:stairs")
        #expect(DashboardFloor(floorId: "f", name: "F", icon: "", level: 1).displayIcon == "mdi:home-floor-1")
        #expect(DashboardFloor(floorId: "f", name: "F").displayIcon == "mdi:home")
    }

    @Test func aStatesDomainIsThePartBeforeTheDot() {
        #expect(DashboardEntityState(entityId: "binary_sensor.door", state: "on").domain == "binary_sensor")
        #expect(DashboardEntityState.domain(of: "sensor.a.b") == "sensor")
        #expect(DashboardEntityState.domain(of: "nodot") == "nodot")
    }

    @Test func aFeatureIsSupportedWhenItsBitIsSet() {
        let cover = DashboardEntityState(entityId: "cover.blind", state: "open", attributes: ["supported_features": 11])
        #expect(cover.supportsFeature(1))
        #expect(cover.supportsFeature(8))
        #expect(!cover.supportsFeature(4))
        #expect(!DashboardEntityState(entityId: "cover.blind", state: "open").supportsFeature(1))
    }

    // MARK: - Order

    @Test func entitiesAreWalkedInTheServersOrderThenWhatAppearedSinceSorted() {
        let hass = HomeAssistantSnapshot(
            states: ["light.b", "light.a", "light.z", "light.c"]
                .map { DashboardEntityState(entityId: $0, state: "on") },
            entityOrder: ["light.z", "light.gone", "light.b"]
        )
        #expect(hass.entityIds == ["light.z", "light.b", "light.a", "light.c"])
    }

    @Test func withoutTheServersOrderEntitiesAreSorted() {
        let hass = HomeAssistantSnapshot(
            states: ["light.b", "light.a", "light.c"].map { DashboardEntityState(entityId: $0, state: "on") }
        )
        #expect(hass.entityIds == ["light.a", "light.b", "light.c"])
    }

    @Test func theFirstOfTwoStatesWithTheSameIdIsKept() {
        let hass = HomeAssistantSnapshot(states: [
            DashboardEntityState(entityId: "light.a", state: "on"),
            DashboardEntityState(entityId: "light.a", state: "off"),
        ])
        #expect(hass.states["light.a"]?.state == "on")
    }

    // MARK: - Context

    @Test func anEntitysOwnAreaWinsOverItsDevices() {
        var hass = FixtureHome.snapshot
        hass.entities["switch.coffee_machine"] = DashboardEntityRegistryEntry(
            entityId: "switch.coffee_machine",
            deviceId: "dev_coffee",
            areaId: "garage"
        )
        let context = hass.context(of: "switch.coffee_machine")
        #expect(context.device?.id == "dev_coffee")
        #expect(context.area?.areaId == "garage")
        #expect(context.floor == nil)
    }

    @Test func anEntityIsInItsDevicesAreaAndThatAreasFloor() {
        let context = FixtureHome.snapshot.context(of: "switch.coffee_machine")
        #expect(context.entry?.platform == "tuya")
        #expect(context.device?.id == "dev_coffee")
        #expect(context.area?.areaId == "kitchen")
        #expect(context.floor?.floorId == "ground")
    }

    @Test func aDeviceWithoutAnAreaIsInItsParentsArea() {
        let hass = FixtureHome.snapshot
        #expect(hass.context(of: "sensor.remote_battery").area?.areaId == "living_room")
        let remote = hass.devices["dev_remote"]
        #expect(remote.flatMap(hass.areaId(of:)) == "living_room")
    }

    @Test func anEntityTheRegistryDoesNotKnowHasNoContext() {
        let context = FixtureHome.snapshot.context(of: "light.porch")
        #expect(context == DashboardEntityContext(entry: nil, device: nil, area: nil, floor: nil))
    }

    @Test func lookingUpNothingFindsNothing() {
        let hass = FixtureHome.snapshot
        #expect(hass.area(nil) == nil)
        #expect(hass.area("cellar") == nil)
        #expect(hass.floor(nil) == nil)
        #expect(hass.floor("upstairs")?.name == "Upstairs")
    }

    // MARK: - Areas by floor

    @Test func areasAreGroupedByFloorAndAFloorWithoutAreasStaysListed() {
        let hierarchy = AreasFloorHierarchy(floors: FixtureHome.floors, areas: FixtureHome.areas)
        #expect(hierarchy.floors == [
            AreasFloorHierarchy.Floor(id: "ground", areas: ["living_room", "kitchen"]),
            AreasFloorHierarchy.Floor(id: "upstairs", areas: ["bedroom", "attic"]),
            AreasFloorHierarchy.Floor(id: "basement", areas: []),
        ])
        #expect(hierarchy.areas == ["garage"])
    }

    @Test func anEmptyFloorIdIsNoFloor() {
        let hierarchy = AreasFloorHierarchy(
            floors: [],
            areas: [DashboardArea(areaId: "hall", name: "Hall", floorId: "")]
        )
        #expect(hierarchy.areas == ["hall"])
    }
}
