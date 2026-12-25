import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The settings' pages the app draws: each is the page of its kind, reached from the native home's
/// stack and from a settings row that leads to another page.
///
/// `.sharedState`: the pages read the server from their own tasks, which see the shared `Current`
/// the stub server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeConfigPageViewTests {
    /// Every page of the app's own table.
    private static var pages: [NativeConfigPage] {
        NativeConfigPage.fixedPages.map(\.page) + [
            .automationsUsing(blueprint: "a.yaml"),
            .scriptsUsing(blueprint: "a.yaml"),
        ]
    }

    /// One of each of the registries' pages, the ones with an id or a query among them.
    private static let registriesRoutes: [RegistriesRoute] = [
        .areas, .area(areaId: "kitchen"), .labels, .categories(scope: .automation), .tags, .people,
        .person(personId: "anna"), .zones, .newZone, .zone(entityId: "zone.home"), .users,
        .device(deviceId: "hue"), .integration(domain: "hue"), .addIntegration(domain: nil, brand: nil),
        .addIntegration(domain: "hue", brand: nil), .applicationCredentials, .addHelper(domain: nil),
        .addHelper(domain: "input_boolean"), .entitySettings(entityId: "light.ceiling"),
    ]

    @Test func everyPageIsDrawnByItsOwnView() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        var kinds: Set<String> = []

        for page in Self.pages {
            let body = NativeConfigPageView(viewModel: viewModel, page: page).body
            kinds.insert(String(describing: type(of: body)))
        }

        #expect(kinds == ["AnyView"])
        #expect(Self.pages.count == NativeConfigPage.fixedPages.count + 2)
    }

    @Test func aRegistriesPageIsDrawnByTheKitFromItsRoute() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        var kinds: Set<String> = []

        for route in Self.registriesRoutes {
            let body = NativeSettingsPageView(viewModel: viewModel, page: .registries(route)).body
            kinds.insert(String(describing: type(of: body)))
        }
        let own = NativeSettingsPageView(viewModel: viewModel, page: .config(.system)).body

        // One view type for all of them: either the kit's page of a route, or one of the app's table.
        #expect(kinds.count == 1)
        #expect(kinds.first?.contains("RegistriesRouteView") == true)
        #expect(kinds == [String(describing: type(of: own))])
    }

    /// One of each of the system's pages, the ones with an id or a query among them.
    private static let systemRoutes: [SystemPagesRoute] = [
        .backupOverview, .backups(SystemPagesQuery()), .backupDetails(id: "abc"), .backupSettings,
        .backupLocation(agentId: "backup.local"), .general, .logs(SystemPagesQuery("search=zha")), .systemInformation,
        .entityIdFormat, .ai, .labs(SystemPagesQuery()), .network, .storage, .hardware, .hardwareAll,
        .toolsState(SystemPagesQuery()), .toolsAction(SystemPagesQuery("service=light.turn_on")), .toolsTemplate,
        .toolsEvent, .toolsStatistics(SystemPagesQuery()), .dhcp(SystemPagesQuery()), .ssdp(SystemPagesQuery()),
        .zeroconf(SystemPagesQuery()),
    ]

    @Test func aSystemsPageIsDrawnByTheKitFromItsRoute() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        var kinds: Set<String> = []

        for route in Self.systemRoutes {
            let body = NativeSettingsPageView(viewModel: viewModel, page: .system(route)).body
            kinds.insert(String(describing: type(of: body)))
        }
        let registries = NativeSettingsPageView(viewModel: viewModel, page: .registries(.labels)).body

        // One view type for every page, whichever draws it: the kit's route views and the app's
        // sheet for the system information among its arms.
        #expect(kinds == [String(describing: type(of: registries))])
        #expect(kinds.first?.contains("SystemPagesRouteView") == true)
        #expect(kinds.first?.contains("NativeSystemInformationView") == true)
    }

    @Test func aSystemsPageIsLaidOutInTheStack() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        for route in [SystemPagesRoute.backupOverview, .logs(SystemPagesQuery()), .network, .ssdp(SystemPagesQuery())] {
            let controller = UIHostingController(rootView: NavigationStack {
                NativeSettingsPageView(viewModel: viewModel, page: .system(route))
                    .nativeHomeEnvironment(viewModel)
            })
            controller.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
            controller.view.layoutIfNeeded()
            #expect(controller.view.bounds.width == 390, "\(route)")
        }
    }

    /// The system information is the repairs with a sheet over them, not a page of its own.
    @Test func theSystemInformationIsDrawnOverTheRepairs() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let body = NativeSystemInformationView(viewModel: viewModel).body
        #expect(String(describing: type(of: body)).contains("NativeConfigPageView"))
        #expect(
            String(describing: type(of: body)).contains("SheetPresentationModifier")
                || String(describing: type(of: body)).contains("ModifiedContent")
        )

        let driver = await SwiftUIScreenDriver.show(
            NativeSettingsPageView(viewModel: viewModel, page: .system(.systemInformation))
                .nativeHomeEnvironment(viewModel)
        )
        defer { driver.close() }
        let isOver = await driver.waitUntil { driver.presented != nil }
        #expect(isOver)
    }

    @Test func aRegistriesPageIsLaidOutInTheStack() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        for route in [RegistriesRoute.labels, .zones, .users, .addHelper(domain: nil)] {
            let driver = await SwiftUIScreenDriver.show(
                NativeSettingsPageView(viewModel: viewModel, page: .registries(route))
                    .nativeHomeEnvironment(viewModel),
                size: CGSize(width: 390, height: 844)
            )
            #expect(driver.depth == 1)
            #expect(!driver.views(of: UIView.self).isEmpty)
            driver.close()
        }
    }

    @Test func aPageIsLaidOutInTheStack() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let driver = await SwiftUIScreenDriver.show(
            NativeConfigPageView(viewModel: viewModel, page: .system).nativeHomeEnvironment(viewModel),
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }

        #expect(driver.depth == 1)
        #expect(!driver.views(of: UIView.self).isEmpty)
    }

    @Test func aSettingsPageIsADestinationOfTheNativeHomesStack() async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeDestinationView(viewModel: viewModel, route: Self.areasRoute, isHomeRoot: false) {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("Bar item")
                }
            },
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }

        #expect(NativeSettingsPage(route: Self.areasRoute) == .registries(.areas))
        #expect(!driver.views(of: UIView.self).isEmpty)
    }

    /// A dashboards' page draws no way out of its own at the root of a sheet: it is given the sheet's.
    @Test func aDashboardsPageAtTheRootOfASheetHasTheSheetsWayOut() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let route = NativeSettingsPage.dashboards(.resources).route
        for isSheetRoot in [true, false] {
            let driver = await SwiftUIScreenDriver.show(
                NativeHomeDestinationView(
                    viewModel: viewModel,
                    route: route,
                    isHomeRoot: false,
                    isSheetRoot: isSheetRoot
                ) {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Way out") {}
                    }
                },
                size: CGSize(width: 390, height: 844)
            )
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains("Way out") == isSheetRoot)
            driver.close()
        }
    }

    @Test func aRowLeadsToThePageTheAppDrawsAndNoOther() async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        var destinations: [String: Bool] = [:]
        let driver = await SwiftUIScreenDriver.show(
            DestinationProbe(paths: Self.probedPaths) { destinations[$0] = $1 }
                .modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }

        #expect(destinations == [
            "/config/logs": true,
            "/config/cloud": true,
            "/config/devices/device/hue": true,
            "/config/zone/edit/zone.home": true,
            "/config/helpers/add?domain=input_boolean": true,
            "/config/entities/entity/light.ceiling": true,
            "/config/entities/entity/light.ceiling/labels": true,
            "/config/entities/entity/light.ceiling/voice": true,
            "/config/backup/details/abc": true,
            "/config/logs?search=zha": true,
            "/config/repairs?dialog=system-health": true,
            "/config/dhcp": true,
            "/config/tools/action-history": false,
            "/config/tools/debug-console": false,
        ])
    }

    /// The settings are an administrator's: a row leads nowhere for anybody else.
    @Test func aRowLeadsNowhereForSomeoneWhoIsNotAnAdministrator() async throws {
        let viewModel = await NativeHomeStubServer.install(
            reply: NativeHomeStubServer.homeReply(isAdmin: false)
        ).loadedViewModel()
        var destinations: [String: Bool] = [:]
        let driver = await SwiftUIScreenDriver.show(
            DestinationProbe(paths: ["/config/logs", "/config/labels"]) { destinations[$0] = $1 }
                .modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }

        #expect(destinations == ["/config/logs": false, "/config/labels": false])
    }

    private static let areasRoute = NativeSettingsPage.registries(.areas).route
    private static let probedPaths = [
        "/config/logs", "/config/cloud", "/config/devices/device/hue", "/config/zone/edit/zone.home",
        "/config/helpers/add?domain=input_boolean", "/config/entities/entity/light.ceiling",
        "/config/entities/entity/light.ceiling/labels", "/config/entities/entity/light.ceiling/voice",
        "/config/backup/details/abc", "/config/logs?search=zha", "/config/repairs?dialog=system-health",
        "/config/dhcp", "/config/tools/action-history", "/config/tools/debug-console",
    ]

    @Test func theSettingsOfTheNativeHomeAreTheApps() async throws {
        let coordinator = MockAppCoordinator()
        let tabBar = NativeTabBarNativeHomeFixture.viewModel(
            suiteName: "NativeConfigPageViewTests.settings",
            coordinator: coordinator
        )

        tabBar.nativeHome.router.onOpenSettings?()

        let shown = await waitUntil { coordinator.showSettingsCalled }
        #expect(shown)
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        for _ in 0 ..< 500 where !condition() {
            try? await Task.sleep(for: .milliseconds(20))
        }
        return condition()
    }

    /// A row of a settings page, asking where each of its addresses leads.
    private struct DestinationProbe: View {
        @Environment(\.dashboardConfigDestination) private var destination
        let paths: [String]
        let found: (String, Bool) -> Void

        var body: some View {
            VStack {
                ForEach(paths, id: \.self) { path in
                    let page = destination(path)
                    Text(path)
                        .onAppear { found(path, page != nil) }
                }
            }
        }
    }
}
