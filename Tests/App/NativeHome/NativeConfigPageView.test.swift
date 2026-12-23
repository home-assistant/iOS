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
        NativeConfigPage.fixedPages.map(\.page)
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
        #expect(Self.pages.count == NativeConfigPage.fixedPages.count)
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
            "/config/cloud": false,
            "/config/devices/device/hue": true,
            "/config/zone/edit/zone.home": true,
            "/config/helpers/add?domain=input_boolean": true,
            "/config/entities/entity/light.ceiling": true,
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
