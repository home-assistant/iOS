@testable import HADashboardStrategies
import Testing

/// Ports `test/common/entity/entity_filter.test.ts` (`generateEntityFilter`), then covers what the
/// strategies rely on that it does not: hidden entities, hidden platforms and domains, and
/// `findEntities`.
struct EntityFilterTests {
    private let hass = EntityFilterFixture.hass

    private func matches(_ filter: EntityFilter, _ entityId: String) -> Bool {
        filter.matches(entityId, in: hass)
    }

    // MARK: - Domain

    @Test func filtersBySingleDomain() {
        let filter = EntityFilter(domain: ["light"])
        #expect(matches(filter, "light.living_room"))
        #expect(!matches(filter, "switch.kitchen"))
    }

    @Test func filtersByMultipleDomains() {
        let filter = EntityFilter(domain: ["light", "switch"])
        #expect(matches(filter, "light.living_room"))
        #expect(matches(filter, "switch.kitchen"))
        // Entities without a state never match.
        #expect(!matches(filter, "switch.fan"))
        #expect(!matches(filter, "sensor.temperature"))
    }

    // MARK: - Device class

    @Test func filtersBySingleDeviceClass() {
        let filter = EntityFilter(deviceClass: ["temperature"])
        #expect(matches(filter, "sensor.temperature"))
        #expect(!matches(filter, "sensor.humidity"))
    }

    @Test func filtersByMultipleDeviceClasses() {
        let filter = EntityFilter(deviceClass: ["temperature", "humidity"])
        #expect(matches(filter, "sensor.temperature"))
        #expect(matches(filter, "sensor.humidity"))
        #expect(!matches(filter, "light.living_room"))
    }

    @Test func entitiesWithoutDeviceClassDoNotMatchANamedOne() {
        let filter = EntityFilter(deviceClass: ["test"])
        #expect(!matches(filter, "climate.thermostat"))
        #expect(!matches(filter, "media_player.tv"))
    }

    @Test func noneMatchesEntitiesWithoutDeviceClass() {
        let filter = EntityFilter(deviceClass: ["none"])
        #expect(matches(filter, "climate.thermostat"))
        #expect(!matches(filter, "sensor.temperature"))
    }

    // MARK: - Area

    @Test func filtersBySingleArea() {
        let filter = EntityFilter(area: ["living_room"])
        #expect(matches(filter, "light.living_room"))
        #expect(matches(filter, "sensor.temperature"))
        #expect(!matches(filter, "switch.kitchen"))
    }

    @Test func filtersByMultipleAreas() {
        let filter = EntityFilter(area: ["living_room", "kitchen"])
        #expect(matches(filter, "light.living_room"))
        #expect(matches(filter, "switch.kitchen"))
        #expect(!matches(filter, "light.bedroom"))
    }

    // MARK: - Floor

    @Test func filtersByFloor() {
        let filter = EntityFilter(floor: ["main_floor"])
        #expect(matches(filter, "light.living_room"))
        #expect(matches(filter, "switch.kitchen"))
        #expect(matches(filter, "binary_sensor.motion"))
        #expect(!matches(filter, "light.bedroom"))
        #expect(!matches(filter, "switch.basement"))
        // No area, so no floor.
        #expect(!matches(filter, "light.no_area"))
    }

    @Test func filtersByMultipleFloors() {
        let filter = EntityFilter(floor: ["main_floor", "upper_floor"])
        #expect(matches(filter, "light.living_room"))
        #expect(matches(filter, "light.bedroom"))
        #expect(!matches(filter, "switch.basement"))
        #expect(!matches(filter, "light.no_area"))
    }

    // MARK: - Device

    @Test func filtersBySingleDevice() {
        let filter = EntityFilter(device: ["device1"])
        #expect(matches(filter, "light.living_room"))
        #expect(!matches(filter, "switch.kitchen"))
    }

    @Test func filtersByMultipleDevices() {
        let filter = EntityFilter(device: ["device1", "device2"])
        #expect(matches(filter, "light.living_room"))
        #expect(matches(filter, "switch.kitchen"))
        #expect(!matches(filter, "sensor.temperature"))
    }

    // MARK: - Entity category

    @Test func filtersByEntityCategory() {
        let filter = EntityFilter(entityCategory: ["diagnostic"])
        #expect(matches(filter, "sensor.humidity"))
        #expect(!matches(filter, "sensor.temperature"))
    }

    @Test func noneMatchesEntitiesWithoutCategory() {
        let filter = EntityFilter(entityCategory: ["none"])
        #expect(matches(filter, "light.living_room"))
        #expect(!matches(filter, "sensor.humidity"))
    }

    @Test func entitiesWithoutARegistryEntryHaveNoCategory() {
        #expect(matches(EntityFilter(entityCategory: ["none"]), "binary_sensor.unregistered_battery"))
        #expect(!matches(EntityFilter(entityCategory: ["diagnostic"]), "binary_sensor.unregistered_battery"))
    }

    // MARK: - Label

    @Test func filtersBySingleLabel() {
        let filter = EntityFilter(label: ["climate"])
        #expect(matches(filter, "sensor.humidity"))
        #expect(!matches(filter, "sensor.temperature"))
    }

    @Test func filtersByMultipleLabels() {
        let filter = EntityFilter(label: ["climate", "monitoring"])
        #expect(matches(filter, "sensor.humidity"))
        #expect(!matches(filter, "light.living_room"))
    }

    @Test func entitiesWithoutARegistryEntryHaveNoLabels() {
        #expect(!matches(EntityFilter(label: ["climate"]), "binary_sensor.unregistered_battery"))
    }

    // MARK: - Combined

    @Test func everyCriterionHasToMatch() {
        let filter = EntityFilter(domain: ["light"], area: ["living_room"])
        #expect(matches(filter, "light.living_room"))
        #expect(!matches(filter, "light.bedroom"))
        #expect(!matches(filter, "sensor.temperature"))
    }

    @Test func complexCombinations() {
        let filter = EntityFilter(
            domain: ["sensor", "light"],
            deviceClass: ["temperature", "light"],
            area: ["living_room"]
        )
        #expect(matches(filter, "sensor.temperature"))
        #expect(matches(filter, "light.living_room"))
        #expect(!matches(filter, "sensor.humidity"))
        #expect(!matches(filter, "light.bedroom"))
    }

    // MARK: - Empty criteria

    @Test func anEmptyFilterMatchesEveryEntityWithAState() {
        let filter = EntityFilter()
        #expect(matches(filter, "light.living_room"))
        #expect(matches(filter, "switch.kitchen"))
        #expect(!matches(filter, "nonexistent.entity"))
    }

    @Test func anEmptyDomainListMatchesNothing() {
        let filter = EntityFilter(domain: [])
        #expect(!matches(filter, "light.living_room"))
        #expect(!matches(filter, "switch.kitchen"))
    }

    // MARK: - Edge cases

    @Test func nonExistentEntitiesNeverMatch() {
        let filter = EntityFilter(domain: ["light"])
        #expect(!matches(filter, "light.nonexistent"))
        #expect(!matches(filter, "invalid_entity_id"))
    }

    @Test func anEntityWhoseDeviceHasNoAreaIsInNone() {
        #expect(!matches(EntityFilter(area: ["living_room"]), "light.no_area"))
    }

    // MARK: - nil, for "none"

    @Test func nilAreaMatchesEntitiesInNoArea() {
        let filter = EntityFilter(area: [nil])
        #expect(matches(filter, "light.no_area"))
        #expect(!matches(filter, "light.living_room"))
    }

    @Test func anAreaOrNone() {
        let filter = EntityFilter(area: ["living_room", nil])
        #expect(matches(filter, "light.living_room"))
        #expect(matches(filter, "sensor.temperature"))
        #expect(matches(filter, "light.no_area"))
        #expect(!matches(filter, "switch.kitchen"))
    }

    @Test func nilFloorMatchesEntitiesOnNoFloor() {
        let filter = EntityFilter(floor: [nil])
        #expect(matches(filter, "light.no_area"))
        #expect(!matches(filter, "light.living_room"))
    }

    @Test func aFloorOrNone() {
        let filter = EntityFilter(floor: ["main_floor", nil])
        #expect(matches(filter, "light.living_room"))
        #expect(matches(filter, "switch.kitchen"))
        #expect(matches(filter, "light.no_area"))
        #expect(!matches(filter, "light.bedroom"))
    }

    @Test func nilDeviceMatchesEntitiesWithoutOne() {
        let filter = EntityFilter(device: [nil])
        #expect(!matches(filter, "light.living_room"))
        #expect(!matches(filter, "light.no_area"))
        #expect(matches(filter, "binary_sensor.unregistered_battery"))
    }

    @Test func aDeviceOrNone() {
        let filter = EntityFilter(device: ["device1", nil])
        #expect(matches(filter, "light.living_room"))
        #expect(!matches(filter, "switch.kitchen"))
    }

    @Test func nilCombinesWithOtherCriteria() {
        let filter = EntityFilter(domain: ["light"], area: ["living_room", nil])
        #expect(matches(filter, "light.living_room"))
        #expect(matches(filter, "light.no_area"))
        #expect(!matches(filter, "light.bedroom"))
        #expect(!matches(filter, "sensor.temperature"))
    }

    // MARK: - What the strategies add

    @Test func hiddenEntitiesNeverMatch() {
        var hass = hass
        hass.entities["light.living_room"] = DashboardEntityRegistryEntry(
            entityId: "light.living_room",
            deviceId: "device1",
            isHidden: true
        )
        #expect(!EntityFilter().matches("light.living_room", in: hass))
        #expect(!EntityFilter(domain: ["light"]).matches("light.living_room", in: hass))
    }

    @Test func hiddenDomainsAreLeftOut() {
        let filter = EntityFilter(hiddenDomains: ["light", "switch"])
        #expect(!matches(filter, "light.living_room"))
        #expect(!matches(filter, "switch.kitchen"))
        #expect(matches(filter, "sensor.temperature"))
    }

    @Test func hiddenPlatformsAreLeftOutAndNeedARegistryEntry() {
        var hass = hass
        hass.entities["sensor.temperature"] = DashboardEntityRegistryEntry(
            entityId: "sensor.temperature",
            platform: "mobile_app"
        )
        let filter = EntityFilter(hiddenPlatform: ["mobile_app"])
        #expect(!filter.matches("sensor.temperature", in: hass))
        // An entry without a platform is kept.
        #expect(filter.matches("light.living_room", in: hass))
        // No entry, so nothing says which integration provides it.
        #expect(!filter.matches("binary_sensor.unregistered_battery", in: hass))
    }

    @Test func anEntityInADeviceUnderAParentIsInTheParentsArea() {
        var hass = hass
        hass.devices["child"] = DashboardDevice(id: "child", parentDeviceId: "device7")
        hass.entities["switch.basement"] = DashboardEntityRegistryEntry(entityId: "switch.basement", deviceId: "child")
        #expect(EntityFilter(area: ["bedroom"]).matches("switch.basement", in: hass))
        #expect(EntityFilter(floor: ["upper_floor"]).matches("switch.basement", in: hass))
    }

    // MARK: - findEntities

    @Test func findGroupsByTheFirstFilterThatMatchesAndListsEachEntityOnce() {
        let filters = [
            EntityFilter(domain: ["switch"]),
            EntityFilter(area: ["living_room"]),
            EntityFilter(domain: ["light"]),
        ]
        let found = filters.find(
            among: ["light.living_room", "switch.kitchen", "sensor.temperature", "light.bedroom", "switch.basement"],
            in: hass
        )
        #expect(found == [
            "switch.kitchen", "switch.basement", "light.living_room", "sensor.temperature", "light.bedroom",
        ])
    }

    @Test func findLeavesOutWhatTheUserHid() {
        let found = [EntityFilter(domain: ["light"])].find(in: hass, excluding: ["light.bedroom"])
        #expect(found == ["light.living_room", "light.no_area"])
    }

    @Test func noFiltersFindNothing() {
        #expect([EntityFilter]().find(in: hass).isEmpty)
    }
}
