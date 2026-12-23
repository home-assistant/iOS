@testable import HomeAssistant
import Testing

/// Each event is named as the server's event bus names it, and says what to read again.
struct NativeHomeServerEventTests {
    @Test func theEventsAreNamedAsTheServerNamesThem() {
        #expect(Set(NativeHomeServerEvent.allCases.map(\.rawValue)) == [
            "area_registry_updated", "floor_registry_updated", "device_registry_updated", "entity_registry_updated",
            "panels_updated", "lovelace_updated", "repairs_issue_registry_updated", "core_config_updated",
        ])
    }

    @Test(arguments: [
        NativeHomeServerEvent.areaRegistryUpdated, .floorRegistryUpdated, .deviceRegistryUpdated,
        .entityRegistryUpdated, .panelsUpdated, .coreConfigUpdated,
    ])
    func aRegistryChangingReadsTheRegistriesAgain(event: NativeHomeServerEvent) {
        #expect(event.effect == .registries)
    }

    @Test func aDashboardBeingSavedReadsTheDashboardsAgain() {
        #expect(NativeHomeServerEvent.dashboardUpdated.effect == .dashboards)
    }

    @Test func repairsChangingReadsTheRepairsAgain() {
        #expect(NativeHomeServerEvent.repairsUpdated.effect == .repairs)
    }
}
