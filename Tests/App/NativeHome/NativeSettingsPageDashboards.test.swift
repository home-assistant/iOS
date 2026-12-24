import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// The dashboards' settings are the kit's pages, read from their address in full, wherever the
/// frontend's own redirects and older spellings lead; the profile and a My link are not settings.
///
/// `.sharedState`: the page is drawn from the stub server installed in the shared `Current`, which
/// is put back afterwards. Left there, it would answer the requests of every later test.
@MainActor
@Suite(.sharedState)
struct NativeSettingsPageDashboardsTests {
    @Test(arguments: [
        ("/config/lovelace", DashboardsRoute.dashboards),
        ("/config/lovelace/dashboards", .dashboards),
        ("/config/lovelace/dashboards?historyBack=1", .dashboards),
        ("/config/lovelace/resources", .resources),
        ("/config/energy", .energy(EnergyConfigRoute(tab: .electricity))),
        ("/config/energy/electricity", .energy(EnergyConfigRoute(tab: .electricity))),
        ("/config/energy/gas", .energy(EnergyConfigRoute(tab: .gas))),
        ("/config/energy/water", .energy(EnergyConfigRoute(tab: .water))),
        ("/config/energy/nonsense", .energy(EnergyConfigRoute(tab: .electricity))),
    ])
    func aDashboardsAddressIsTheKitsPage(address: String, route: DashboardsRoute) {
        #expect(NativeSettingsPage(address: address) == .dashboards(route))
        // And it comes back from its route of a native stack.
        let page = NativeSettingsPage.dashboards(route)
        #expect(NativeSettingsPage(route: page.route) == page)
        #expect(page.route == "dashboards:" + route.address)
        #expect(page.address == route.address)
    }

    @Test func anEnergyEditorKeepsItsKindAndKey() throws {
        let address = "/config/energy/electricity/grid/new"
        let route = try #require(DashboardsRoute(address: address))
        #expect(NativeSettingsPage(address: address) == .dashboards(route))
        #expect(NativeSettingsPage(route: "dashboards:" + route.address) == .dashboards(route))
        guard case let .energy(energy) = route else {
            Issue.record("not an energy route")
            return
        }
        #expect(energy.editor != nil)
    }

    @Test(arguments: [
        "/profile", "/profile/security", "/profile/preferences", "/_my_redirect/config_energy",
        "/_my_redirect/lovelace_dashboards?historyBack=1",
    ])
    func theProfileAndAMyLinkAreNotSettingsPages(address: String) {
        #expect(DashboardsRoute(address: address) != nil)
        #expect(NativeSettingsPage(address: address) == nil)
        #expect(NativeSettingsPage(route: "dashboards:" + address) == nil)
    }

    /// A page at the root of a sheet can be left; a registries' editor has a "Cancel" of its own.
    @Test func aPageAtTheRootOfASheetIsGivenItsWayOut() {
        #expect(NativeSettingsPage.dashboards(.resources).needsTheSheetsWayOut)
        #expect(NativeSettingsPage.dashboards(.energy(EnergyConfigRoute(tab: .gas))).needsTheSheetsWayOut)
        #expect(NativeSettingsPage.registries(.labels).needsTheSheetsWayOut)
        #expect(NativeSettingsPage.system(.network).needsTheSheetsWayOut)
        #expect(NativeSettingsPage.config(.updates).needsTheSheetsWayOut)
        #expect(!NativeSettingsPage.registries(.entitySettings(entityId: "light.kitchen")).needsTheSheetsWayOut)
    }

    @Test func theSettingsFirstPageIsKnownByTheAddressesTheFrontendSendsThere() {
        #expect(NativeHomeRouter.isSettingsFirstPage("/config"))
        #expect(NativeHomeRouter.isSettingsFirstPage("/config/dashboard"))
        #expect(NativeHomeRouter.isSettingsFirstPage("/config/customize"))
        #expect(!NativeHomeRouter.isSettingsFirstPage("/config/lovelace"))
        #expect(!NativeHomeRouter.isSettingsFirstPage("/profile"))
    }

    /// The frontend's names for the profile's pages open the tab that holds each.
    @Test(arguments: [
        ("/profile", "/profile/general"),
        ("/profile/dashboard", "/profile/general"),
        ("/profile/preferences", "/profile/general"),
        ("/profile/localization", "/profile/general"),
        ("/profile/browser", "/profile/general"),
        ("/profile/general", "/profile/general"),
        ("/profile/security", "/profile/security"),
        ("/profile/security?historyBack=1", "/profile/security"),
        ("/energy", "/energy"),
    ])
    func aProfileSectionOpensTheTabThatHoldsIt(address: String, tab: String) {
        #expect(ProfileSection.tabAddress(for: address) == tab)
        #expect(ProfileSection.tabAddress(for: nil) == nil)
    }

    /// The addresses the frontend redirects, each to the page it ends on.
    @Test func theFrontendsRedirectsLandOnTheirPage() {
        #expect(
            NativeSettingsPage(address: "/config/energy") ==
                .dashboards(.energy(EnergyConfigRoute(tab: .electricity)))
        )
        #expect(NativeSettingsPage(address: "/config/lovelace") == .dashboards(.dashboards))
        // The developer tools' own address is the app's list of them, not their first tab.
        #expect(NativeSettingsPage(address: "/developer-tools") == .config(.tools))
        #expect(NativeSettingsPage(address: "/config/tools") == .config(.tools))
        #expect(NativeSettingsPage.resolved("/developer-tools") == "/developer-tools")
        #expect(NativeSettingsPage(address: "/config/developer-tools") == .config(.toolsYAML))
        // Calling a service became performing an action, under every address it had.
        for address in ["/config/tools/service", "/developer-tools/service", "/config/developer-tools/service"] {
            #expect(NativeSettingsPage(address: address) == .system(.toolsAction(SystemPagesQuery())), "\(address)")
        }
        #expect(
            NativeSettingsPage(address: "/config/tools/service?service=light.turn_on")
                == .system(.toolsAction(SystemPagesQuery("service=light.turn_on")))
        )
        #expect(NativeSettingsPage(address: "/developer-tools/event") == .system(.toolsEvent))
        #expect(NativeSettingsPage(address: "/developer-tools/yaml") == .config(.toolsYAML))
        #expect(NativeSettingsPage.resolved("/config/tools/service?a=b#c") == "/config/tools/action?a=b#c")
    }

    /// Every address the frontend's routers redirect still opens the page it opened before.
    @Test func aRoutersDefaultPageIsThePageOfItsAddress() {
        for (address, page) in FrontendAddressResolver.defaultPages {
            let full = address + "/" + page
            #expect(NativeSettingsPage(address: address) == NativeSettingsPage(address: full), "\(address)")
        }
        let known = FrontendAddressResolver.defaultPages.keys.filter { NativeSettingsPage(address: $0) != nil }
        #expect(Set(known).isSuperset(of: [
            "/config/areas", "/config/automation", "/config/backup", "/config/devices", "/config/hardware",
            "/config/integrations", "/config/lovelace", "/config/scene", "/config/script",
            "/config/voice-assistants",
        ]))
    }

    /// What the server runs decides where an address leads.
    @Test func allTheHardwareIsTheOverviewWithoutASupervisor() {
        let all = NativeSettingsPage(address: "/config/hardware/all", loadedComponents: ["hassio"])
        let none = NativeSettingsPage(address: "/config/hardware/all", loadedComponents: ["energy"])
        #expect(all == .system(.hardwareAll))
        #expect(none == .system(.hardware))
        #expect(NativeSettingsPage(address: "/config/hardware/all") == .system(.hardwareAll))
    }

    @Test func aDashboardsPageIsDrawnByTheKitFromItsRoute() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let routes: [DashboardsRoute] = [
            .dashboards, .resources, .energy(EnergyConfigRoute(tab: .electricity)),
            .energy(EnergyConfigRoute(tab: .gas)),
        ]
        var kinds: Set<String> = []
        for route in routes {
            let body = NativeSettingsPageView(viewModel: viewModel, page: .dashboards(route)).body
            kinds.insert(String(describing: type(of: body)))
            let controller = UIHostingController(rootView: NavigationStack {
                NativeSettingsPageView(viewModel: viewModel, page: .dashboards(route))
                    .nativeHomeEnvironment(viewModel)
            })
            controller.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
            controller.view.layoutIfNeeded()
            #expect(controller.view.bounds.width == 390, "\(route)")
        }
        #expect(kinds.count == 1)
        #expect(kinds.first?.contains("DashboardsRouteView") == true)
    }
}
