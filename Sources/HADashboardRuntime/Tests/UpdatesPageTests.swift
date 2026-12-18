import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// What the updates page lists, in which cards and in which order.
@MainActor
struct UpdatesPageTests {
    /// Install, progress.
    private static let installable = 1 | 4

    private let presenter = DashboardEntityPresenter(
        hass: HomeAssistantSnapshot(
            entities: [
                DashboardEntityRegistryEntry(entityId: "update.core", platform: "hassio"),
                DashboardEntityRegistryEntry(entityId: "update.os", platform: "hassio"),
                DashboardEntityRegistryEntry(entityId: "update.mosquitto", platform: "hassio"),
                DashboardEntityRegistryEntry(entityId: "update.bulb", deviceId: "bulb", platform: "zha"),
                DashboardEntityRegistryEntry(entityId: "update.plug", deviceId: "plug", platform: "zha"),
                DashboardEntityRegistryEntry(entityId: "update.hacs", deviceId: "hacs", platform: "hacs"),
                DashboardEntityRegistryEntry(entityId: "update.router", platform: "fritz"),
            ],
            devices: [
                DashboardDevice(id: "bulb", name: "Desk bulb", areaId: "office"),
                DashboardDevice(id: "plug", name: "Plug"),
                DashboardDevice(id: "hacs", name: "HACS", isService: true),
            ],
            areas: [DashboardArea(areaId: "office", name: "Office")]
        ),
        strings: DashboardStrings(),
        describer: DashboardEntityDescriber()
    )

    private func update(
        _ entityId: String,
        _ state: String = "on",
        title: String? = nil,
        features: Int = installable,
        _ attributes: [String: Any] = [:]
    ) throws -> HAEntity {
        var all = attributes.merging(["supported_features": features, "latest_version": "2.0"]) { first, _ in first }
        all["title"] = title
        return try #require(Fixtures.entity(entityId, state, all))
    }

    @Test func homeAssistantComesFirstThenEachIntegrationByNameThenTheApps() throws {
        let page = try UpdatesPage(
            entities: [
                update("update.mosquitto", title: "Mosquitto broker"),
                update("update.plug", title: "Firmware"),
                update("update.os", title: "Home Assistant Operating System"),
                update("update.hacs", title: "HACS"),
                update("update.core", title: "Home Assistant Core"),
                update("update.bulb", title: "Firmware"),
                update("update.light", "off", title: "Up to date"),
            ],
            presenter: presenter,
            showsSkipped: false
        )

        #expect(page.groups.map(\.kind) == [
            .system, .integration(domain: "hacs"), .integration(domain: "zha"), .apps,
        ])
        #expect(page.groups[0].rows.map(\.entityId) == ["update.core", "update.os"])
        #expect(page.groups[2].rows.map(\.entityId) == ["update.bulb", "update.plug"])
        #expect(!page.groups[0].showsUpdateAll)
        #expect(page.groups[3].showsUpdateAll)
    }

    @Test func aRowSaysItsDevicesNameAndAreaButAServiceHasNone() throws {
        let page = try UpdatesPage(
            entities: [
                update("update.bulb", title: "Firmware", ["skipped_version": "1.5", "in_progress": true]),
                update("update.plug", title: "Firmware"),
                update("update.hacs", title: "HACS"),
            ],
            presenter: presenter,
            showsSkipped: false
        )
        let rows = page.groups.flatMap(\.rows)

        #expect(rows.first { $0.entityId == "update.bulb" } == UpdateRow(
            entityId: "update.bulb",
            name: "Desk bulb",
            areaName: "Office",
            hasArea: true,
            title: "Firmware",
            latestVersion: "2.0",
            isSkipped: true,
            isInstalling: true
        ))
        #expect(rows.first { $0.entityId == "update.plug" }?.hasArea == true)
        #expect(rows.first { $0.entityId == "update.plug" }?.areaName == nil)
        #expect(rows.first { $0.entityId == "update.hacs" }?.hasArea == false)
    }

    @Test func skippedUpdatesAreListedApartOnlyWhenAskedFor() throws {
        let skipped = try update("update.bulb", "off", title: "Firmware", ["skipped_version": "2.0"])

        #expect(UpdatesPage(entities: [skipped], presenter: presenter, showsSkipped: false).isEmpty)
        let shown = UpdatesPage(entities: [skipped], presenter: presenter, showsSkipped: true)
        #expect(shown.skipped.map(\.entityId) == ["update.bulb"])
    }

    @Test func whatCannotBeInstalledFromHereIsListedApart() throws {
        let page = try UpdatesPage(
            entities: [update("update.router", title: "FRITZ!OS", features: 0)],
            presenter: presenter,
            showsSkipped: false
        )

        #expect(page.groups.isEmpty)
        #expect(page.notInstallable.map(\.entityId) == ["update.router"])
    }

    @Test func progressIsReadOnlyWhenTheUpdateSaysItReportsIt() throws {
        let withProgress = try update("update.bulb", title: "Firmware", ["update_percentage": 40])
        let withoutProgress = try update("update.plug", title: "Firmware", features: 1, ["update_percentage": 40])

        #expect(UpdateRules.row(withProgress, presenter: presenter).progress == 40)
        #expect(UpdateRules.row(withoutProgress, presenter: presenter).progress == nil)
    }
}
