@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What the history and activity pages call each source, and what they offer to pick.
@MainActor
struct DashboardTargetChoiceTests {
    private let context = DashboardPreviewFixtures.context

    @Test func anEntityIsItsNameUnderItsAreaAndDevice() {
        let inAnArea = DashboardTargetChoice(item: .entity("light.ceiling"), context: context)
        let onADevice = DashboardTargetChoice(item: .entity("sensor.remote_battery"), context: context)
        let nowhere = DashboardTargetChoice(item: .entity("weather.home"), context: context)

        #expect(inAnArea.name == "Ceiling light")
        #expect(inAnArea.context == "Living room")
        #expect(inAnArea.icon == context.presenter.icon(
            entityId: "light.ceiling",
            entity: context.states.entity("light.ceiling")
        ))
        // The device's area, as its entity has none of its own.
        #expect(onADevice.context == "Living room ▸ Remote")
        #expect(nowhere.context == nil)
    }

    @Test func aDeviceIsItsNameInItsArea() {
        let remote = DashboardTargetChoice(item: .device("remote"), context: context)
        let printer = DashboardTargetChoice(item: .device("printer"), context: context)
        let gone = DashboardTargetChoice(item: .device("gone"), context: context)

        #expect(remote.name == "Remote")
        #expect(remote.context == "Living room")
        #expect(remote.icon == .devicesIcon)
        #expect(printer.name == "Printer")
        #expect(printer.context == nil)
        #expect(gone.name == "gone")
    }

    @Test func anAreaIsItsNameOnItsFloorWithItsIcon() {
        let kitchen = DashboardTargetChoice(item: .area("kitchen"), context: context)
        let attic = DashboardTargetChoice(item: .area("attic"), context: context)

        #expect(kitchen.name == "Kitchen")
        #expect(kitchen.context == "Ground floor")
        #expect(kitchen.icon == MaterialDesignIcons(
            serversideValueNamed: "mdi:silverware-fork-knife",
            fallback: .abTestingIcon
        ))
        #expect(kitchen.icon != .textureBoxIcon)
        #expect(attic.name == "Attic")
        #expect(attic.context == nil)
        #expect(attic.icon == .textureBoxIcon)
    }

    @Test func aFloorAndALabelAreTheirNames() {
        let floor = DashboardTargetChoice(item: .floor("first"), context: context)
        let label = DashboardTargetChoice(item: .label("energy"), context: context)

        #expect(floor.name == "First floor")
        #expect(floor.context == nil)
        #expect(floor.icon == MaterialDesignIcons(serversideValueNamed: "mdi:home-floor-1", fallback: .abTestingIcon))
        #expect(label.name == "energy")
        #expect(label.context == nil)
        #expect(label.icon == .labelOutlineIcon)
    }

    @Test func everythingThatCanBePickedIsOfferedByKindInNameOrder() {
        let all = DashboardTargetChoice.all(in: context)

        #expect(all.map(\.kind) == [.entities, .devices, .areas])
        let entities = all[0].choices.map(\.name)
        #expect(entities.count == context.states.all.count)
        #expect(entities == entities.sorted { $0.localizedStandardCompare($1) == .orderedAscending })
        #expect(all[1].choices.map(\.name) == ["Coffee machine", "Printer", "Remote"])
        #expect(all[2].choices.map(\.name) == [
            "Attic",
            "Bedroom",
            "First floor",
            "Ground floor",
            "Hallway",
            "Kitchen",
            "Living room",
        ])
    }

    @Test func eachKindIsNamedAndHoldsItsItems() {
        let strings = DashboardPanelStrings()

        #expect(DashboardTargetChoice.Kind.allCases.map { $0.title(strings) } == [
            "Entities",
            "Devices",
            "Areas",
            "Labels",
        ])
        #expect(DashboardTargetChoice.Kind.of(.entity("light.ceiling")) == .entities)
        #expect(DashboardTargetChoice.Kind.of(.device("remote")) == .devices)
        #expect(DashboardTargetChoice.Kind.of(.area("kitchen")) == .areas)
        #expect(DashboardTargetChoice.Kind.of(.floor("ground")) == .areas)
        #expect(DashboardTargetChoice.Kind.of(.label("energy")) == .labels)
    }
}
