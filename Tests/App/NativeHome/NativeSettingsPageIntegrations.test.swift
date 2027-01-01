import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The connectivity list and the integrations' panels are found by their address in full (the
/// network a Z-Wave or a Thread page is of is in its query), come back from their route of a
/// native stack, and are pushed for an administrator from a tap, a link, the settings and the
/// search. LoRaWAN's addresses are no page of the app's.
@MainActor
struct NativeSettingsPageIntegrationsTests {
    @Test(arguments: [
        ("/config/connectivity", IntegrationsRoute.connectivity),
        ("/config/zha", .zha(.dashboard)),
        ("/config/zha/dashboard", .zha(.dashboard)),
        ("/config/zha/dashboard?config_entry=01jentry", .zha(.dashboard)),
        ("/config/zha/add", .zha(.add(viaIEEE: nil))),
        ("/config/zha/add/00:0d:6f:00:0a:90:69:e7", .zha(.add(viaIEEE: "00:0d:6f:00:0a:90:69:e7"))),
        ("/config/zha/groups", .zha(.groups)),
        ("/config/zha/group/7", .zha(.group(id: 7))),
        ("/config/zha/group-add", .zha(.addGroup)),
        ("/config/zha/device/00:0d:6f:00:0a:90:69:e7", .zha(.device(ieee: "00:0d:6f:00:0a:90:69:e7", tab: nil))),
        (
            "/config/zha/device/00:0d:6f:00:0a:90:69:e7/clusters",
            .zha(.device(ieee: "00:0d:6f:00:0a:90:69:e7", tab: .clusters))
        ),
        ("/config/zha/visualization", .zha(.visualization(deviceId: nil))),
        ("/config/zha/visualization/dev1", .zha(.visualization(deviceId: "dev1"))),
        ("/config/zha/options", .zha(.options)),
        ("/config/zha/network-info", .zha(.networkInfo)),
        ("/config/zha/network-health", .zha(.networkHealth)),
        ("/config/zha/section/zha_options", .zha(.section(id: "zha_options"))),
        ("/config/zwave_js", .zwaveJS(.picker)),
        ("/config/zwave_js/picker", .zwaveJS(.picker)),
        ("/config/zwave_js/dashboard?config_entry=01jentry", .zwaveJS(.dashboard(configEntry: "01jentry"))),
        ("/config/zwave_js/add?config_entry=01jentry", .zwaveJS(.add(configEntry: "01jentry"))),
        (
            "/config/zwave_js/node_config/dev1?config_entry=01jentry",
            .zwaveJS(.nodeConfig(deviceId: "dev1", configEntry: "01jentry"))
        ),
        ("/config/zwave_js/statistics?config_entry=01jentry", .zwaveJS(.statistics(configEntry: "01jentry"))),
        ("/config/zwave_js/logs?config_entry=01jentry", .zwaveJS(.logs(configEntry: "01jentry"))),
        ("/config/zwave_js/provisioned?config_entry=01jentry", .zwaveJS(.provisioned(configEntry: "01jentry"))),
        ("/config/zwave_js/network-info?config_entry=01jentry", .zwaveJS(.networkInfo(configEntry: "01jentry"))),
        ("/config/zwave_js/options?config_entry=01jentry", .zwaveJS(.options(configEntry: "01jentry"))),
        (
            "/config/zwave_js/visualization?config_entry=01jentry",
            .zwaveJS(.visualization(configEntry: "01jentry"))
        ),
        ("/config/matter", .matter(.dashboard)),
        ("/config/matter/dashboard", .matter(.dashboard)),
        ("/config/matter/add", .matter(.add)),
        ("/config/matter/options", .matter(.options)),
        ("/config/matter/visualization", .matter(.visualization)),
        ("/config/thread", .thread(.dashboard(configEntryId: nil))),
        ("/config/thread/dashboard", .thread(.dashboard(configEntryId: nil))),
        ("/config/thread?config_entry=01jentry", .thread(.dashboard(configEntryId: "01jentry"))),
        ("/config/thread/network-info/01jdataset", .thread(.networkInfo(datasetId: "01jdataset", configEntryId: nil))),
        ("/config/bluetooth", .bluetooth(.dashboard)),
        ("/config/bluetooth/dashboard", .bluetooth(.dashboard)),
        ("/config/bluetooth/adapter-info", .bluetooth(.adapterInfo)),
        ("/config/bluetooth/advertisement-monitor", .bluetooth(.advertisementMonitor(address: nil))),
        ("/config/bluetooth/connection-monitor", .bluetooth(.connectionMonitor(source: nil))),
        ("/config/bluetooth/visualization", .bluetooth(.visualization)),
        ("/config/mqtt", .mqtt(.dashboard)),
        ("/config/mqtt/dashboard", .mqtt(.dashboard)),
        ("/config/mqtt/visualization", .mqtt(.visualization)),
        ("/config/infrared", .infrared(.dashboard)),
        ("/config/infrared/dashboard", .infrared(.dashboard)),
        ("/config/infrared/devices", .infrared(.devices)),
        ("/config/radio-frequency", .radioFrequency(.dashboard)),
        ("/config/radio-frequency/dashboard", .radioFrequency(.dashboard)),
        ("/config/radio-frequency/devices", .radioFrequency(.devices)),
        ("/config/modbus", .modbus(.dashboard)),
        ("/config/serial", .serial(.dashboard)),
    ])
    func anIntegrationsAddressIsTheKitsPageWithItsIdsAndQuery(address: String, route: IntegrationsRoute) {
        #expect(NativeSettingsPage(address: address) == .integrations(route))
        #expect(NativeSettingsPage(address: address, loadedComponents: ["zha", "zwave_js"]) == .integrations(route))
    }

    /// The address an integration's page and an entry's row lead to (`IntegrationConfigPanel`) is
    /// a page of the app's for each of the slice's protocols.
    @Test(arguments: [
        "bluetooth",
        "infrared",
        "matter",
        "modbus",
        "mqtt",
        "radio_frequency",
        "thread",
        "usb",
        "zha",
        "zwave_js",
    ])
    func anIntegrationsPanelIsAPageByTheAddressTheKitGivesForIt(domain: String) throws {
        let panel = try #require(IntegrationConfigPanel.address(forDomain: domain))
        let entry = try #require(IntegrationConfigPanel.address(forDomain: domain, entryId: "01jentry"))
        guard case .integrations = NativeSettingsPage(address: panel) else {
            Issue.record("\(panel) is no page of the integrations'")
            return
        }
        guard case let .integrations(route) = NativeSettingsPage(address: entry) else {
            Issue.record("\(entry) is no page of the integrations'")
            return
        }
        if domain == "zwave_js" {
            #expect(route == .zwaveJS(.dashboard(configEntry: "01jentry")))
        }
        if domain == "thread" {
            #expect(route == .thread(.dashboard(configEntryId: "01jentry")))
        }
    }

    /// LoRaWAN is read by the kit, and the app draws only a placeholder for it: it has no page, and
    /// the app says so.
    @Test(arguments: ["/config/lorawan", "/config/lorawan/devices"])
    func aPlaceholdersAddressIsNoPage(address: String) {
        #expect(IntegrationsRoute(address: address) != nil)
        #expect(NativeSettingsPage(address: address) == nil)
        #expect(NativeSettingsPage(route: NativeSettingsPage.integrationsRoutePrefix + address) == nil)
    }

    @Test(arguments: ["/config/zigbee", "/config/zhax", "/config/connectivityx", "/knx", "/insteon", "/hacs"])
    func anyOtherAddressIsNoPage(address: String) {
        #expect(NativeSettingsPage(address: address) == nil)
    }

    /// The app's own table has no page for them, nor had: the kit's are the only ones.
    @Test func theAppsTableHasNoIntegrationsPageOfItsOwn() {
        #expect(NativeConfigPage(address: "/config/connectivity") == nil)
        #expect(NativeConfigPage(address: "/config/zha/dashboard") == nil)
        #expect(NativeSettingsPage(route: "config:/config/connectivity") == nil)
    }

    @Test(arguments: [
        IntegrationsRoute.connectivity, .zha(.dashboard), .zha(.group(id: 7)),
        .zha(.device(ieee: "00:0d:6f:00:0a:90:69:e7", tab: .bindings)), .zwaveJS(.picker),
        .zwaveJS(.dashboard(configEntry: "01jentry")),
        .zwaveJS(.nodeConfig(deviceId: "dev1", configEntry: "01jentry")), .matter(.dashboard), .matter(.add),
        .thread(.dashboard(configEntryId: nil)), .thread(.dashboard(configEntryId: "01jentry")),
        .thread(.networkInfo(datasetId: "01jdataset", configEntryId: nil)), .bluetooth(.dashboard),
        .bluetooth(.adapterInfo), .mqtt(.dashboard), .infrared(.devices), .radioFrequency(.dashboard),
        .modbus(.dashboard), .serial(.dashboard),
    ])
    func anIntegrationsPageComesBackFromItsRouteAndItsAddress(route: IntegrationsRoute) {
        let page = NativeSettingsPage.integrations(route)
        #expect(NativeSettingsPage(route: page.route) == page)
        #expect(NativeSettingsPage(address: page.address) == page)
        #expect(page.route == NativeSettingsPage.integrationsRoutePrefix + route.address)
        #expect(page.address == route.address)
        #expect(page.hashValue == NativeSettingsPage.integrations(route).hashValue)
        #expect(page.needsTheSheetsWayOut)
    }

    @Test func aRouteIsToldApartFromTheOtherKinds() {
        #expect(NativeSettingsPage.integrations(.connectivity).route == "integrations:/config/connectivity")
        #expect(NativeSettingsPage.integrationsRoutePrefix == "integrations:")
        // A route names a page of its own kind only.
        #expect(NativeSettingsPage(route: "integrations:/config/labels") == nil)
        #expect(NativeSettingsPage(route: "integrations:/config/voice-assistants") == nil)
        #expect(NativeSettingsPage(route: "registries:/config/zha/dashboard") == nil)
        #expect(NativeSettingsPage(route: "voice:/config/connectivity") == nil)
        #expect(NativeSettingsPage(route: "integrations:") == nil)
        #expect(NativeSettingsPage(route: "/config/connectivity") == nil)
        // Two pages are the same when their routes are.
        let pages: Set<NativeSettingsPage> = [
            .integrations(.connectivity), .integrations(.connectivity), .integrations(.zha(.dashboard)),
            .integrations(.zwaveJS(.dashboard(configEntry: "a"))),
            .integrations(.zwaveJS(.dashboard(configEntry: "b"))),
            .voice(.assistants), .registries(.labels), .config(.updates),
        ]
        #expect(pages.count == 7)
    }

    /// What the panels' rows lead to in other parts of the settings are pages the app draws.
    @Test(arguments: [
        "/config/devices/dashboard?historyBack=1&config_entry=01jentry&status=disabled",
        "/config/entities?historyBack=1&config_entry=01jentry", "/config/devices/device/abc123",
        "/config/analytics?section=zwave", "/config/thread",
    ])
    func aRowThatLeadsOutOfTheSliceLeadsToAPage(address: String) {
        #expect(NativeSettingsPage(address: address) != nil)
    }

    // MARK: - The router

    private func router(isAdmin: Bool = true) -> (NativeHomeRouter, NativeHomeRouterDataSourceStub) {
        let router = NativeHomeRouter(context: DashboardContext())
        let dataSource = NativeHomeRouterDataSourceStub()
        dataSource.isAdmin = isAdmin
        router.dataSource = dataSource
        router.didMove(to: "/home")
        return (router, dataSource)
    }

    /// Polls `condition` while the main actor keeps turning, for ten seconds at most.
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        for _ in 0 ..< 1000 where !condition() {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    @Test func aTapPushesAPanelWithItsIdAndItsQuery() {
        let (router, dataSource) = router()

        router.openPage("/config/connectivity")
        router.openPage("/config/zha/device/00:11/bindings")
        router.openPage("/config/zwave_js/node_config/dev1?config_entry=01jentry")
        router.navigate(to: "/config/thread/network-info/01jdataset")

        #expect(router.path == [
            "integrations:/config/connectivity",
            "integrations:" + IntegrationsRoute.zha(.device(ieee: "00:11", tab: .bindings)).address,
            "integrations:" + IntegrationsRoute.zwaveJS(.nodeConfig(deviceId: "dev1", configEntry: "01jentry")).address,
            "integrations:" + IntegrationsRoute.thread(.networkInfo(datasetId: "01jdataset", configEntryId: nil))
                .address,
        ])
        #expect(
            router.path.compactMap(NativeSettingsPage.init(route:)) == [
                .integrations(.connectivity), .integrations(.zha(.device(ieee: "00:11", tab: .bindings))),
                .integrations(.zwaveJS(.nodeConfig(deviceId: "dev1", configEntry: "01jentry"))),
                .integrations(.thread(.networkInfo(datasetId: "01jdataset", configEntryId: nil))),
            ]
        )
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aLinkPushesANetworksDashboard() async {
        let (router, dataSource) = router()

        router.open(address: "/config/zwave_js/dashboard?config_entry=01jentry")
        let isPushed = await waitUntil { !router.path.isEmpty }
        #expect(isPushed)

        #expect(router.path.count == 1)
        #expect(
            router.path.first.flatMap(NativeSettingsPage.init(route:))
                == .integrations(.zwaveJS(.dashboard(configEntry: "01jentry")))
        )
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aPanelIsNotForSomeoneWhoIsNotAnAdministrator() async {
        let (router, dataSource) = router(isAdmin: false)

        router.openPage("/config/zha/dashboard")
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/zha/dashboard"))

        router.unsupportedAction = nil
        router.open(address: "/config/connectivity")
        let isRefused = await waitUntil { router.unsupportedAction != nil }
        #expect(isRefused)
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/connectivity"))
        withExtendedLifetime(dataSource) {}
    }

    /// LoRaWAN still has no native version: the app says so.
    @Test(arguments: ["/config/lorawan", "/config/lorawan/devices"])
    func aPlaceholdersAddressStillSaysItHasNoNativeVersion(address: String) {
        let (router, dataSource) = router()

        router.openPage(address)

        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page(address))
        withExtendedLifetime(dataSource) {}
    }

    @Test func aPanelIsNeitherAViewOfTheHomeNorTakenAwayWhenTheHomeChanges() {
        let (router, dataSource) = router()
        router.openPage("/config/matter/dashboard")

        #expect(router.currentViewPath == NativeHomePath.overview)
        router.dashboardDidChange()
        #expect(router.path == ["integrations:" + IntegrationsRoute.matter(.dashboard).address])
        withExtendedLifetime(dataSource) {}
    }

    // MARK: - The settings and the search

    @Test func theSettingsRowAndTheSearchLeadToTheConnectivityList() throws {
        #expect(ConfigDashboardPage.connectivity.path == "/config/connectivity")
        #expect(NativeSettingsPage(address: ConfigDashboardPage.connectivity.path) == .integrations(.connectivity))
        let admin = NativeHomeSearchSettings.items(hass: HomeAssistantSnapshot(user: DashboardUser(
            id: "u",
            isAdmin: true
        )))
        let found = try #require(admin.first { $0.title == ConfigDashboardPage.connectivity.title })
        #expect(found.kind == .setting)
        #expect(found.target == .setting("home_assistant." + ConfigDashboardPage.connectivity.rawValue))
        #expect(
            NativeHomeSearchSettings.homeAssistantPage("home_assistant." + ConfigDashboardPage.connectivity.rawValue)
                .flatMap { NativeSettingsPage(address: $0.path) } == .integrations(.connectivity)
        )
        // Nobody else is offered it.
        let anyone = NativeHomeSearchSettings.items(hass: HomeAssistantSnapshot(user: DashboardUser(
            id: "u",
            isAdmin: false
        )))
        #expect(!anyone.contains { $0.title == ConfigDashboardPage.connectivity.title })
    }
}
