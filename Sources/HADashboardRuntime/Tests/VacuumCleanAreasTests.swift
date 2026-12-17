@testable import HADashboardRuntime
import Testing

/// Which areas a vacuum can be sent to, and what sending it there asks of the server.
struct VacuumCleanAreasTests {
    private let hass = HomeAssistantSnapshot(
        areas: [
            DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground"),
            DashboardArea(areaId: "garage", name: "Garage"),
            DashboardArea(areaId: "bedroom", name: "Bedroom", floorId: "upstairs"),
            DashboardArea(areaId: "living", name: "Living room", floorId: "ground"),
            DashboardArea(areaId: "attic", name: "Attic", floorId: "top"),
        ],
        floors: [
            DashboardFloor(floorId: "ground", name: "Ground"),
            DashboardFloor(floorId: "upstairs", name: "Upstairs"),
            DashboardFloor(floorId: "top", name: "Top"),
        ]
    )

    @Test func theMappedAreasAreTheKeysOfTheVacuumsMapping() {
        let entry: HADashboardValue = [
            "entity_id": "vacuum.robot",
            "options": ["vacuum": ["area_mapping": ["kitchen": ["1"], "garage": ["4", "5"]]]],
        ]
        #expect(VacuumCleanAreas.mappedAreaIds(inEntry: entry) == ["kitchen", "garage"])
        #expect(VacuumCleanAreas.mappedAreaIds(inEntry: ["options": [:]]).isEmpty)
        #expect(VacuumCleanAreas.mappedAreaIds(inEntry: nil).isEmpty)
    }

    @Test func theAreasAreLaidOutByFloorThenTheOnesOnNone() {
        let sections = VacuumCleanAreas.sections(
            mappedAreaIds: ["living", "kitchen", "garage", "bedroom", "gone"],
            hass: hass
        )
        #expect(sections.map(\.floor?.floorId) == ["ground", "upstairs", nil])
        // In the order the home has its areas, not the mapping's.
        #expect(sections.map { $0.areas.map(\.areaId) } == [["kitchen", "living"], ["bedroom"], ["garage"]])
    }

    @Test func aVacuumWithNothingMappedHasNoSections() {
        #expect(VacuumCleanAreas.sections(mappedAreaIds: [], hass: hass).isEmpty)
        #expect(VacuumCleanAreas.sections(mappedAreaIds: ["gone"], hass: hass).isEmpty)
        #expect(!VacuumCleanAreas.hasMapping(mappedAreaIds: ["gone"], hass: hass))
        #expect(VacuumCleanAreas.hasMapping(mappedAreaIds: ["gone", "attic"], hass: hass))
    }

    @Test func areasAreCleanedInTheOrderTheyWerePicked() {
        var selection: [String] = []
        for areaId in ["living", "kitchen", "garage", "kitchen"] {
            selection = VacuumCleanAreas.toggling(areaId, in: selection)
        }
        #expect(selection == ["living", "garage"])
        #expect(VacuumCleanAreas.call(entityId: "vacuum.robot", areaIds: selection) == HADashboardServiceCall(
            domain: "vacuum",
            service: "clean_area",
            target: ["entity_id": "vacuum.robot"],
            data: ["cleaning_area_id": ["living", "garage"]]
        ))
    }
}
