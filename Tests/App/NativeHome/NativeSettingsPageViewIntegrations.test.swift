import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The connectivity list and the integrations' panels as the app draws them: each is the kit's
/// page of its route, in the native home's stack and from a row of another page that leads to it.
///
/// `.sharedState`: the pages read the server from their own tasks, which see the shared `Current`
/// the stub server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeSettingsPageViewIntegrationsTests {
    @Test func aPanelIsDrawnByTheKitFromItsRoute() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()

        let body = NativeSettingsPageView(viewModel: viewModel, page: .integrations(.connectivity)).body

        #expect(String(describing: type(of: body)).contains("IntegrationsRouteView"))
    }

    @Test func aPanelIsLaidOutInTheStack() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let routes: [IntegrationsRoute] = [
            .connectivity, .zha(.dashboard), .zwaveJS(.picker), .matter(.dashboard),
            .thread(.dashboard(configEntryId: nil)), .bluetooth(.dashboard), .mqtt(.dashboard),
            .infrared(.dashboard), .radioFrequency(.dashboard), .modbus(.dashboard),
        ]
        for route in routes {
            let driver = await SwiftUIScreenDriver.show(
                NativeSettingsPageView(viewModel: viewModel, page: .integrations(route))
                    .nativeHomeEnvironment(viewModel),
                size: CGSize(width: 390, height: 844)
            )
            #expect(driver.depth == 1)
            #expect(!driver.views(of: UIView.self).isEmpty)
            driver.close()
        }
    }

    @Test func aPushedPanelIsDrawnFromItsRouteOfTheStack() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let route = NativeSettingsPage.integrations(.zwaveJS(.dashboard(configEntry: "01jentry"))).route
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeDestinationView(viewModel: viewModel, route: route, isHomeRoot: false) {
                ToolbarItem(placement: .topBarTrailing) { EmptyView() }
            },
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }

        #expect(driver.depth == 1)
        #expect(NativeSettingsPage(route: route) == .integrations(.zwaveJS(.dashboard(configEntry: "01jentry"))))
    }

    /// A row of a page (a protocol of the connectivity list, a panel's own pages, a device, the
    /// devices and entities of an entry) leads to the page at its address, read in full. LoRaWAN's
    /// and the serial ports' rows lead nowhere of the app's.
    @Test func aRowLeadsToAPanelByItsAddress() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        var destinations: [String: Bool] = [:]
        let driver = await SwiftUIScreenDriver.show(
            DestinationProbe(paths: Self.probedPaths) { destinations[$0] = $1 }
                .modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        _ = await driver.waitUntil { destinations.count == Self.probedPaths.count }

        #expect(destinations == [
            "/config/connectivity": true,
            "/config/zha/dashboard": true,
            "/config/zha/device/00:11/clusters": true,
            "/config/zwave_js/dashboard?config_entry=01jentry": true,
            "/config/zwave_js/node_config/dev1?config_entry=01jentry": true,
            "/config/matter": true,
            "/config/thread": true,
            "/config/bluetooth": true,
            "/config/mqtt": true,
            "/config/infrared": true,
            "/config/radio-frequency": true,
            "/config/modbus": true,
            "/config/devices/device/abc123": true,
            "/config/entities?historyBack=1&config_entry=01jentry": true,
            "/config/lorawan": false,
            "/config/serial": false,
        ])
    }

    /// The settings are an administrator's: a row leads nowhere for anybody else.
    @Test func aRowLeadsNowhereForSomeoneWhoIsNotAnAdministrator() async {
        let viewModel = await NativeHomeStubServer.install(
            reply: NativeHomeStubServer.homeReply(isAdmin: false)
        ).loadedViewModel()
        var destinations: [String: Bool] = [:]
        let paths = ["/config/connectivity", "/config/zha/dashboard"]
        let driver = await SwiftUIScreenDriver.show(
            DestinationProbe(paths: paths) { destinations[$0] = $1 }
                .modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        _ = await driver.waitUntil { destinations.count == paths.count }

        #expect(destinations == ["/config/connectivity": false, "/config/zha/dashboard": false])
    }

    /// The pages say their words in the app's language where the app draws them.
    @Test func thePagesWordsAreTheApps() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        var words: DashboardIntegrationsStrings?
        let driver = await SwiftUIScreenDriver.show(
            WordsProbe { words = $0 }.modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        _ = await driver.waitUntil { words != nil }

        #expect(words === NativeHomeWords.current.integrations)
        #expect(words?.connectivityTitle == L10n.NativeHome.Integrations.Common.connectivityTitle)
        #expect(words?.zha.commonClusters == L10n.NativeHome.Integrations.Zha.commonClusters)
    }

    private static let probedPaths = [
        "/config/connectivity", "/config/zha/dashboard", "/config/zha/device/00:11/clusters",
        "/config/zwave_js/dashboard?config_entry=01jentry", "/config/zwave_js/node_config/dev1?config_entry=01jentry",
        "/config/matter", "/config/thread", "/config/bluetooth", "/config/mqtt", "/config/infrared",
        "/config/radio-frequency", "/config/modbus", "/config/devices/device/abc123",
        "/config/entities?historyBack=1&config_entry=01jentry", "/config/lorawan", "/config/serial",
    ]

    /// Reads the panels' words from where a page would.
    private struct WordsProbe: View {
        @Environment(\.dashboardIntegrationsStrings) private var strings
        let found: (DashboardIntegrationsStrings) -> Void

        var body: some View {
            Text(strings.connectivityTitle)
                .onAppear { found(strings) }
        }
    }

    /// Asks where a settings row would lead for each path, as a page's row does.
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
