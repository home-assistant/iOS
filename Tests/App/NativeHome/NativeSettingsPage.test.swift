import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// A settings page is found by its address in full: the registries' pages with their ids and the
/// query they read, the app's own table with neither, and each comes back from its route of a
/// native stack.
@MainActor
struct NativeSettingsPageTests {
    @Test(arguments: [
        ("/config/areas", RegistriesRoute.areas),
        ("/config/areas/dashboard", .areas),
        ("/config/areas/area/living_room", .area(areaId: "living_room")),
        ("/config/labels", .labels),
        ("/config/category/automation", .categories(scope: .automation)),
        ("/config/category/helpers", .categories(scope: .helpers)),
        ("/config/tags", .tags),
        ("/config/person", .people),
        ("/config/person/edit/anna", .person(personId: "anna")),
        ("/config/zone", .zones),
        ("/config/zone/new", .newZone),
        ("/config/zone/edit/zone.home", .zone(entityId: "zone.home")),
        ("/config/users", .users),
        ("/config/devices/device/abc123", .device(deviceId: "abc123")),
        ("/config/devices/device/abc123?historyBack=1", .device(deviceId: "abc123")),
        ("/config/integrations/integration/hue", .integration(domain: "hue")),
        ("/config/integrations/integration/hue#entry", .integration(domain: "hue")),
        ("/config/integrations/dashboard/add", .addIntegration(domain: nil, brand: nil)),
        ("/config/integrations/dashboard/add?domain=hue", .addIntegration(domain: "hue", brand: nil)),
        ("/config/integrations/dashboard/add?brand=google", .addIntegration(domain: nil, brand: "google")),
        ("/config/integrations/add", .addIntegration(domain: nil, brand: nil)),
        ("/config/integrations/add?domain=hue", .addIntegration(domain: "hue", brand: nil)),
        ("/config/application_credentials", .applicationCredentials),
        ("/config/helpers/add", .addHelper(domain: nil)),
        ("/config/helpers/add?domain=input_boolean", .addHelper(domain: "input_boolean")),
        ("/config/entities/entity/light.ceiling", .entitySettings(entityId: "light.ceiling")),
        ("/config/entities/entity/light.ceiling/labels", .entityLabels(entityId: "light.ceiling")),
        ("/config/entities/entity/light.ceiling/voice", .entityVoice(entityId: "light.ceiling")),
        ("/config/zone/new?latitude=52.1&longitude=4.3", .newZoneAt(latitude: 52.1, longitude: 4.3)),
    ])
    func aRegistriesAddressIsTheKitsPageWithItsIdsAndQuery(address: String, route: RegistriesRoute) {
        #expect(NativeSettingsPage(address: address) == .registries(route))
    }

    @Test(arguments: [
        ("/config/updates?filter=hue", NativeConfigPage.updates),
        ("/config/devices", .devices),
        ("/config/integrations/dashboard", .integrations),
        ("/config/helpers", .helpers),
        ("/config/entities", .entities),
        ("/developer-tools/yaml", .toolsYAML),
        ("/config/repairs", .repairs),
        ("/config/repairs?dialog=other", .repairs),
    ])
    func anAddressOfTheAppsTableIsItsPage(address: String, page: NativeConfigPage) {
        #expect(NativeSettingsPage(address: address) == .config(page))
    }

    @Test(arguments: [
        "/config", "/config/category/dashboards", "/config/zone/edit", "/config/person/edit",
        "/config/areas/area/", "/config/devices/device/abc/extra", "/hacs", "/home", "",
    ])
    func anyOtherAddressIsNoPage(address: String) {
        #expect(NativeSettingsPage(address: address) == nil)
    }

    @Test(arguments: [
        RegistriesRoute.areas, .area(areaId: "living room"), .labels, .categories(scope: .script), .tags, .people,
        .person(personId: "anna"), .zones, .newZone, .zone(entityId: "zone.home"), .users,
        .device(deviceId: "abc123"), .integration(domain: "hue"), .addIntegration(domain: nil, brand: nil),
        .addIntegration(domain: "hue", brand: nil), .applicationCredentials, .addHelper(domain: nil),
        .addHelper(domain: "input_boolean"), .entitySettings(entityId: "light.ceiling"),
        .entityLabels(entityId: "light.ceiling"), .entityVoice(entityId: "light.ceiling"),
        .newZoneAt(latitude: 52.1, longitude: 4.3),
    ])
    func aRegistriesPageComesBackFromItsRouteAndItsAddress(route: RegistriesRoute) {
        let page = NativeSettingsPage.registries(route)
        #expect(NativeSettingsPage(route: page.route) == page)
        #expect(NativeSettingsPage(address: page.address) == page)
        #expect(page.route == NativeSettingsPage.registriesRoutePrefix + route.address)
        #expect(page.address == route.address)
    }

    @Test func aPageOfTheAppsTableKeepsItsOwnRoute() {
        let page = NativeSettingsPage.config(.updates)
        #expect(page.route == NativeConfigPage.updates.route)
        #expect(page.address == "/config/updates")
        #expect(NativeSettingsPage(route: page.route) == page)
    }

    @Test func aRouteIsToldApartFromTheDashboardsViewsAndTheOtherKind() {
        #expect(NativeSettingsPage.registries(.labels).route == "registries:/config/labels")
        #expect(
            NativeSettingsPage.registries(.addHelper(domain: "timer")).route
                == "registries:/config/helpers/add?domain=timer"
        )
        #expect(NativeSettingsPage(route: "/lovelace/rooms") == nil)
        #expect(NativeSettingsPage(route: "areas-kitchen") == nil)
        #expect(NativeSettingsPage(route: "/config/labels") == nil)
        // A route names a page of its own kind only.
        #expect(NativeSettingsPage(route: "registries:/config/logs") == nil)
        #expect(NativeSettingsPage(route: "system:/config/labels") == nil)
        #expect(NativeSettingsPage(route: "config:/config/logs") == nil)
        #expect(NativeSettingsPage(route: "system:") == nil)
        #expect(NativeSettingsPage(route: "config:/config/labels") == nil)
        #expect(NativeSettingsPage(route: "registries:") == nil)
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

    @Test func aTapPushesARegistriesPageWithItsQuery() {
        let (router, dataSource) = router()

        router.openPage("/config/helpers/add?domain=input_boolean")
        router.openPage("/config/zone/edit/zone.home")
        router.openPage("/config/person/edit/anna")

        #expect(router.path == [
            "registries:/config/helpers/add?domain=input_boolean",
            "registries:/config/zone/edit/zone.home",
            "registries:/config/person/edit/anna",
        ])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    /// An entity's labels and voice assistants, which its details' rows lead to.
    @Test func anEntitysLabelsAndVoicePagesArePushedForAnAdministrator() async {
        let (router, dataSource) = router()

        router.openPage("/config/entities/entity/light.ceiling/labels")
        router.open(address: "/config/entities/entity/light.ceiling/voice")
        let isPushed = await waitUntil { router.path.count == 2 }

        #expect(isPushed)
        #expect(router.path == [
            "registries:/config/entities/entity/light.ceiling/labels",
            "registries:/config/entities/entity/light.ceiling/voice",
        ])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func anEntitysLabelsAndVoicePagesAreNotForAnybodyElse() {
        let (router, dataSource) = router(isAdmin: false)

        router.openPage("/config/entities/entity/light.ceiling/labels")
        router.openPage("/config/entities/entity/light.ceiling/voice")

        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction != nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aLinkPushesARegistriesPageWithItsQuery() async {
        let (router, dataSource) = router()

        router.open(address: "/config/integrations/dashboard/add?domain=hue")
        let isPushed = await waitUntil { !router.path.isEmpty }

        #expect(isPushed)
        #expect(router.path == ["registries:/config/integrations/dashboard/add?domain=hue"])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aRegistriesPageIsNotForSomeoneWhoIsNotAnAdministrator() async {
        let (router, dataSource) = router(isAdmin: false)

        router.openPage("/config/labels")
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/labels"))

        router.unsupportedAction = nil
        router.open(address: "/config/users")
        let isRefused = await waitUntil { router.unsupportedAction != nil }
        #expect(isRefused)
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/users"))
        withExtendedLifetime(dataSource) {}
    }

    @Test func aRegistriesPageIsNeitherAViewOfTheHomeNorTakenAwayWhenTheHomeChanges() {
        let (router, dataSource) = router()
        router.openPage("/config/devices/device/abc")

        #expect(router.currentViewPath == NativeHomePath.overview)
        router.dashboardDidChange()
        #expect(router.path == ["registries:/config/devices/device/abc"])
        withExtendedLifetime(dataSource) {}
    }

    // MARK: - The system's pages

    private static func query(_ items: (String, String)...) -> SystemPagesQuery {
        SystemPagesQuery(items: items.map { SystemPagesQuery.Item(name: $0.0, value: $0.1) })
    }

    private static let systemAddresses: [(String, SystemPagesRoute)] = [
        ("/config/backup", .backupOverview),
        ("/config/backup/overview", .backupOverview),
        ("/config/backup/backups", .backups(SystemPagesQuery())),
        ("/config/backup/backups?type=manual&search=night", .backups(query(("type", "manual"), ("search", "night")))),
        ("/config/backup/details/abc123", .backupDetails(id: "abc123")),
        ("/config/backup/settings", .backupSettings),
        ("/config/backup/app-update-backups", .backupAppUpdates),
        ("/config/backup/location/backup.local", .backupLocation(agentId: "backup.local")),
        ("/config/general", .general),
        ("/config/logs", .logs(SystemPagesQuery())),
        ("/config/logs?search=zha&level=error", .logs(query(("search", "zha"), ("level", "error")))),
        ("/config/logs?provider=supervisor", .logs(query(("provider", "supervisor")))),
        ("/config/repairs?dialog=system-health", .systemInformation),
        ("/config/entity-id-format", .entityIdFormat),
        ("/config/ai", .ai),
        ("/config/labs", .labs(SystemPagesQuery())),
        ("/config/labs?domain=kitchen_sink&preview_feature=special", .labs(query(
            ("domain", "kitchen_sink"),
            ("preview_feature", "special")
        ))),
        ("/config/network", .network),
        ("/config/storage", .storage),
        ("/config/hardware", .hardware),
        ("/config/hardware/overview", .hardware),
        ("/config/hardware/all", .hardwareAll),
        ("/config/tools/state", .toolsState(SystemPagesQuery())),
        ("/config/tools/state?search=sun", .toolsState(query(("search", "sun")))),
        ("/developer-tools/state", .toolsState(SystemPagesQuery())),
        ("/config/developer-tools/statistics?search=energy", .toolsStatistics(query(("search", "energy")))),
        ("/config/tools/action?service=light.turn_on", .toolsAction(query(("service", "light.turn_on")))),
        ("/developer-tools/service", .toolsAction(SystemPagesQuery())),
        ("/developer-tools/service?service=light.turn_on", .toolsAction(query(("service", "light.turn_on")))),
        ("/config/tools/service", .toolsAction(SystemPagesQuery())),
        ("/developer-tools/service/", .toolsAction(SystemPagesQuery())),
        ("/developer-tools/service/?service=light.turn_on", .toolsAction(query(("service", "light.turn_on")))),
        ("/config/tools/template", .toolsTemplate),
        ("/developer-tools/event", .toolsEvent),
        ("/config/dhcp", .dhcp(SystemPagesQuery())),
        ("/config/dhcp?mac_address=AA:BB", .dhcp(query(("mac_address", "AA:BB")))),
        ("/config/ssdp", .ssdp(SystemPagesQuery())),
        ("/config/zeroconf", .zeroconf(SystemPagesQuery())),
    ]

    @Test func aSystemsAddressIsTheKitsPageWithItsIdsAndQuery() {
        for (address, route) in Self.systemAddresses {
            #expect(NativeSettingsPage(address: address) == .system(route), "\(address)")
        }
    }

    @Test func aSystemsPageComesBackFromItsRouteAndItsAddress() {
        for (address, route) in Self.systemAddresses {
            let page = NativeSettingsPage.system(route)
            #expect(NativeSettingsPage(route: page.route) == page, "\(address)")
            #expect(NativeSettingsPage(address: page.address) == page, "\(address)")
            #expect(page.route == NativeSettingsPage.systemRoutePrefix + route.address)
            #expect(page.address == route.address)
        }
        #expect(
            NativeSettingsPage.system(.logs(Self.query(("search", "zha"))))
                .route == "system:/config/logs?search=zha"
        )
        #expect(NativeSettingsPage.system(.systemInformation).route == "system:/config/repairs?dialog=system-health")
    }

    @Test func pagesAreToldApartByTheirQuery() {
        let plain = NativeSettingsPage.system(.logs(SystemPagesQuery()))
        let searched = NativeSettingsPage.system(.logs(Self.query(("search", "zha"))))
        #expect(plain != searched)
        #expect(Set([plain, searched, plain]).count == 2)
        #expect(plain.hashValue == NativeSettingsPage(address: "/config/logs")?.hashValue)
    }

    /// What the kit's route does not draw keeps its note: nothing of the app's stands in for it.
    @Test(arguments: [
        "/config/tools/action-history", "/config/tools/debug-console", "/config/backup/details",
        "/config/backup/location/", "/config/hardware/other",
    ])
    func whatTheSystemsRouteDoesNotCoverIsNoPage(address: String) {
        #expect(NativeSettingsPage(address: address) == nil)
    }

    @Test func aTapPushesASystemsPageWithItsQuery() {
        let (router, dataSource) = router()

        router.openPage("/config/logs?search=zha")
        router.openPage("/config/backup/details/abc123")
        router.openPage("/config/repairs?dialog=system-health")

        #expect(router.path == [
            "system:/config/logs?search=zha",
            "system:/config/backup/details/abc123",
            "system:/config/repairs?dialog=system-health",
        ])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aLinkPushesASystemsPageWithItsQuery() async {
        let (router, dataSource) = router()

        router.open(address: "/config/tools/state?search=sun")
        let isPushed = await waitUntil { !router.path.isEmpty }

        #expect(isPushed)
        #expect(router.path == ["system:/config/tools/state?search=sun"])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func whatHasNoNativeVersionIsStillSaid() async {
        let (router, dataSource) = router()

        router.openPage("/config/tools/action-history")
        #expect(router.path.isEmpty)
        #expect(
            router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/tools/action-history")
        )

        router.unsupportedAction = nil
        router.open(address: "/config/tools/debug-console")
        let isRefused = await waitUntil { router.unsupportedAction != nil }
        #expect(isRefused)
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/tools/debug-console"))
        withExtendedLifetime(dataSource) {}
    }

    @Test func aSystemsPageIsNotForSomeoneWhoIsNotAnAdministrator() async {
        let (router, dataSource) = router(isAdmin: false)

        router.openPage("/config/backup")
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/backup"))

        router.unsupportedAction = nil
        router.open(address: "/config/logs?search=zha")
        let isRefused = await waitUntil { router.unsupportedAction != nil }
        #expect(isRefused)
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/logs"))
        withExtendedLifetime(dataSource) {}
    }

    @Test func aSystemsPageIsNeitherAViewOfTheHomeNorTakenAwayWhenTheHomeChanges() {
        let (router, dataSource) = router()
        router.openPage("/config/network")

        #expect(router.currentViewPath == NativeHomePath.overview)
        router.dashboardDidChange()
        #expect(router.path == ["system:/config/network"])
        withExtendedLifetime(dataSource) {}
    }
}
