import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// What a search of the server finds, and in what order.
@MainActor
struct DashboardSearchTests {
    private func hass(isAdmin: Bool) -> HomeAssistantSnapshot {
        HomeAssistantSnapshot(
            entities: [
                DashboardEntityRegistryEntry(entityId: "light.counter", deviceId: "bulb", name: "Counter light"),
                DashboardEntityRegistryEntry(entityId: "sensor.hall", areaId: "hall", name: "Hall temperature"),
            ],
            devices: [
                DashboardDevice(id: "bulb", name: "Hue bulb", areaId: "kitchen"),
                DashboardDevice(id: "nameless"),
            ],
            areas: [
                DashboardArea(areaId: "kitchen", name: "Kitchen", icon: "mdi:stove", floorId: "ground"),
                DashboardArea(areaId: "hall", name: "Hall"),
            ],
            floors: [DashboardFloor(floorId: "ground", name: "Ground floor")],
            user: DashboardUser(id: "u", isAdmin: isAdmin)
        )
    }

    private func presenter(isAdmin: Bool) -> DashboardEntityPresenter {
        DashboardEntityPresenter(
            hass: hass(isAdmin: isAdmin),
            strings: DashboardStrings(),
            describer: DashboardEntityDescriber()
        )
    }

    private func entities() throws -> [HAEntity] {
        try [
            #require(Fixtures.entity("light.counter", "on")),
            #require(Fixtures.entity("sensor.hall", "21")),
        ]
    }

    @Test func theKindsAreTheQuickBarsSections() {
        #expect(DashboardSearchKind.allCases.map(\.rawValue) == ["page", "setting", "entity", "device", "area"])
    }

    @Test func anEntityIsFoundWithWhereItIs() throws {
        let items = try DashboardSearch.items(entities: entities(), presenter: presenter(isAdmin: false))
        let counter = try #require(items.first { $0.target == .entity("light.counter") })
        #expect(counter.kind == .entity)
        #expect(counter.title == "Counter light")
        #expect(counter.secondary == "Kitchen · Hue bulb")
        #expect(counter.keywords == ["light.counter"])
        let hall = try #require(items.first { $0.target == .entity("sensor.hall") })
        #expect(hall.secondary == "Hall")
    }

    @Test func devicesAndAreasAreAnAdministratorsToSearch() throws {
        let anyone = try DashboardSearch.items(entities: entities(), presenter: presenter(isAdmin: false))
        #expect(Set(anyone.map(\.kind)) == [.entity])

        let admin = try DashboardSearch.items(entities: entities(), presenter: presenter(isAdmin: true))
        // A device with no name is not listed.
        #expect(admin.filter { $0.kind == .device }.map(\.target) == [.device("bulb")])
        #expect(admin.first { $0.target == .device("bulb") }?.secondary == "Kitchen")
        let kitchen = try #require(admin.first { $0.target == .area("kitchen") })
        #expect(kitchen.secondary == "Ground floor")
        #expect(kitchen.icon == .stoveIcon)
    }

    private func item(_ title: String, secondary: String? = nil, keywords: [String] = []) -> DashboardSearchItem {
        DashboardSearchItem(
            kind: .page,
            target: .page("/\(title)"),
            title: title,
            secondary: secondary,
            keywords: keywords
        )
    }

    @Test func everyWordHasToBeFoundSomewhere() {
        let items = [
            item("Kitchen light", secondary: "Kitchen"),
            item("Hall light", secondary: "Hall"),
            item("Garage door", keywords: ["cover.garage"]),
        ]
        #expect(DashboardSearch.results(items, matching: "light kitchen").map(\.title) == ["Kitchen light"])
        #expect(DashboardSearch.results(items, matching: "cover.gar").map(\.title) == ["Garage door"])
        #expect(DashboardSearch.results(items, matching: "attic").isEmpty)
    }

    @Test func caseAndAccentsDoNotMatter() {
        let items = [item("Café lamp")]
        #expect(DashboardSearch.results(items, matching: "CAFE").map(\.title) == ["Café lamp"])
    }

    @Test func aTitleThatStartsWithTheSearchComesFirst() {
        let items = [
            item("Ceiling light"),
            item("The lightest"),
            item("Spotlights"),
            item("Lights"),
            item("Lamp", secondary: "Light switch"),
        ]
        #expect(DashboardSearch.results(items, matching: "light").map(\.title) == [
            // Starts with it, then a word starts with it, then has it, then only the line under it.
            "Lights", "Ceiling light", "The lightest", "Spotlights", "Lamp",
        ])
    }

    @Test func withNoSearchEverythingIsFoundInTheOrderOfTheTitles() {
        let items = [item("b"), item("A"), item("c")]
        #expect(DashboardSearch.results(items, matching: "  ").map(\.title) == ["A", "b", "c"])
    }
}
