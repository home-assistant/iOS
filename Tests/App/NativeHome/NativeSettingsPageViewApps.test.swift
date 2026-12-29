import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The Apps pages as the app draws them: each is the kit's page of its route, in the native home's
/// stack and from a row of another page that leads to it, on a server that has the Supervisor.
///
/// `.sharedState`: the pages read the server from their own tasks, which see the shared `Current`
/// the stub server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeSettingsPageViewAppsTests {
    private func viewModel(isAdmin: Bool = true, hasSupervisor: Bool = true) async -> NativeHomeViewModel {
        await NativeHomeStubServer.install(reply: NativeHomeStubServer.homeReply(
            isAdmin: isAdmin,
            components: hasSupervisor ? ["conversation", "hassio"] : ["conversation"]
        )).loadedViewModel()
    }

    @Test func anAppsPageIsDrawnByTheKitFromItsRoute() async {
        let viewModel = await viewModel()

        let body = NativeSettingsPageView(viewModel: viewModel, page: .apps(.installed)).body

        #expect(String(describing: type(of: body)).contains("AppsRouteView"))
    }

    @Test func anAppsPageIsLaidOutInTheStack() async {
        let viewModel = await viewModel()
        let routes: [AppsRoute] = [
            .installed, .available, .app(slug: "core_ssh", tab: .info, isFromStore: false),
            .app(slug: "core_ssh", tab: .documentation, isFromStore: false),
            .app(slug: "core_ssh", tab: .configuration, isFromStore: false),
            .repositories, .registries, .info, .addRepository(url: "https://example.com/apps"),
            .appOfRepository(slug: "core_ssh", repositoryURL: "https://example.com/apps"),
        ]
        for route in routes {
            let driver = await SwiftUIScreenDriver.show(
                NativeSettingsPageView(viewModel: viewModel, page: .apps(route))
                    .nativeHomeEnvironment(viewModel),
                size: CGSize(width: 390, height: 844)
            )
            #expect(driver.depth == 1)
            #expect(!driver.views(of: UIView.self).isEmpty)
            driver.close()
        }
    }

    @Test func aPushedAppsPageIsDrawnFromItsRouteOfTheStack() async {
        let viewModel = await viewModel()
        let route = NativeSettingsPage.apps(.app(slug: "core_ssh", tab: .info, isFromStore: false)).route
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeDestinationView(viewModel: viewModel, route: route, isHomeRoot: false) {
                ToolbarItem(placement: .topBarTrailing) { EmptyView() }
            },
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }

        #expect(driver.depth == 1)
        #expect(NativeSettingsPage(route: route) == .apps(.app(slug: "core_ssh", tab: .info, isFromStore: false)))
    }

    private static let probedPaths = [
        "/config/apps", "/config/apps/installed", "/config/app/core_ssh/info", "/config/apps/available",
        "/config/apps/repositories", "/config/apps/registries", "/config/apps/info",
        "/config/app/core_ssh/config", "/config/app/core_ssh/logs", "/config/app/core_ssh/documentation",
        "/config/logs?provider=supervisor",
    ]

    private func destinations(of viewModel: NativeHomeViewModel) async -> [String: Bool] {
        var destinations: [String: Bool] = [:]
        let driver = await SwiftUIScreenDriver.show(
            DestinationProbe(paths: Self.probedPaths) { destinations[$0] = $1 }
                .modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        _ = await driver.waitUntil { destinations.count == Self.probedPaths.count }
        return destinations
    }

    /// A row of a page (an app of the list, an app's documentation, configuration and log, the
    /// Supervisor's logs, the store, its repositories and registries) leads to the page at its
    /// address.
    @Test func aRowLeadsToAnAppsPageByItsAddress() async {
        let destinations = await destinations(of: viewModel())

        #expect(destinations == [
            "/config/apps": true,
            "/config/apps/installed": true,
            "/config/app/core_ssh/info": true,
            "/config/apps/available": true,
            "/config/apps/repositories": true,
            "/config/apps/registries": true,
            "/config/apps/info": true,
            "/config/app/core_ssh/config": true,
            "/config/app/core_ssh/logs": true,
            "/config/app/core_ssh/documentation": true,
            "/config/logs?provider=supervisor": true,
        ])
    }

    /// Without the Supervisor there are no apps to lead to: the list's addresses are the note that
    /// says why.
    @Test func aRowLeadsToNoAppsPageWithoutTheSupervisor() async {
        let destinations = await destinations(of: viewModel(hasSupervisor: false))

        #expect(destinations["/config/apps"] == true)
        #expect(destinations["/config/apps/info"] == true)
        #expect(destinations["/config/apps/repositories"] == true)
        #expect(destinations["/config/app/core_ssh/info"] == false)
        #expect(destinations["/config/app/core_ssh/config"] == false)
        #expect(destinations["/config/app/core_ssh/logs"] == false)
    }

    /// The settings are an administrator's: a row leads nowhere for anybody else.
    @Test func aRowLeadsNowhereForSomeoneWhoIsNotAnAdministrator() async {
        let destinations = await destinations(of: viewModel(isAdmin: false))

        #expect(destinations.values.allSatisfy { !$0 })
    }

    /// The pages say their words in the app's language where the app draws them.
    @Test func thePagesWordsAreTheApps() async {
        let viewModel = await viewModel()
        var words: DashboardAppsStrings?
        let driver = await SwiftUIScreenDriver.show(
            WordsProbe { words = $0 }.modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        _ = await driver.waitUntil { words != nil }

        #expect(words === NativeHomeWords.current.apps)
        #expect(words?.caption == FrontendStrings.uiPanelConfigAppsCaption)
        #expect(words?.dashboardUninstallDialogTitle == FrontendStrings.uiPanelConfigAppsDashboardUninstallDialogTitle)
    }

    /// Reads the pages' words from where a page would.
    private struct WordsProbe: View {
        @Environment(\.dashboardAppsStrings) private var strings
        let found: (DashboardAppsStrings) -> Void

        var body: some View {
            Text(strings.caption)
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
