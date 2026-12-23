import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The automation, script and scene editors, the traces and the blueprints as the app draws them:
/// each is the kit's page of its route, in the native home's stack and from a row of another page
/// that leads to it.
///
/// `.sharedState`: the pages read the server from their own tasks, which see the shared `Current`
/// the stub server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeSettingsPageViewAutomationsTests {
    @Test func anEditorsPageIsDrawnByTheKitFromItsRoute() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()

        let body = NativeSettingsPageView(viewModel: viewModel, page: .automations(.blueprints)).body

        #expect(String(describing: type(of: body)).contains("AutomationsRouteView"))
    }

    @Test func anEditorsPageIsLaidOutInTheStack() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let routes: [AutomationsRoute] = [
            .blueprints, .sceneEditor(id: nil), .automationEditor(id: nil), .scriptTrace(id: "good_night"),
        ]
        for route in routes {
            let driver = await SwiftUIScreenDriver.show(
                NativeSettingsPageView(viewModel: viewModel, page: .automations(route))
                    .nativeHomeEnvironment(viewModel),
                size: CGSize(width: 390, height: 844)
            )
            #expect(driver.depth == 1)
            #expect(!driver.views(of: UIView.self).isEmpty)
            driver.close()
        }
    }

    @Test func aPushedEditorIsDrawnFromItsRouteOfTheStack() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let route = NativeSettingsPage.automations(.blueprintEditor(path: "homeassistant/motion_light.yaml")).route
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeDestinationView(viewModel: viewModel, route: route, isHomeRoot: false) {
                ToolbarItem(placement: .topBarTrailing) { EmptyView() }
            },
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }

        #expect(driver.depth == 1)
        #expect(
            NativeSettingsPage(route: route) ==
                .automations(.blueprintEditor(path: "homeassistant/motion_light.yaml"))
        )
    }

    /// A row of a page (an automation's "Edit" and "Traces", a list's "+") leads to the page at its
    /// address, read in full. What uses a blueprint has no page yet, and is said to have none.
    @Test func aRowLeadsToAnEditorByItsAddress() async {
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
            "/config/automation/edit/1700000000001": true,
            "/config/automation/trace/1700000000001?run_id=r1": true,
            "/config/script/edit/new": true,
            "/config/scene/edit/new": true,
            "/config/blueprint/edit/homeassistant/motion_light.yaml": true,
            "/config/automation/dashboard?blueprint=homeassistant%2Fmotion_light.yaml": false,
            "/hacs": false,
        ])
    }

    /// The settings are an administrator's: a row leads nowhere for anybody else.
    @Test func aRowLeadsNowhereForSomeoneWhoIsNotAnAdministrator() async {
        let viewModel = await NativeHomeStubServer.install(
            reply: NativeHomeStubServer.homeReply(isAdmin: false)
        ).loadedViewModel()
        var destinations: [String: Bool] = [:]
        let paths = ["/config/automation/edit/1700000000001", "/config/blueprint/dashboard"]
        let driver = await SwiftUIScreenDriver.show(
            DestinationProbe(paths: paths) { destinations[$0] = $1 }
                .modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        _ = await driver.waitUntil { destinations.count == paths.count }

        #expect(destinations == [
            "/config/automation/edit/1700000000001": false,
            "/config/blueprint/dashboard": false,
        ])
    }

    private static let probedPaths = [
        "/config/automation/edit/1700000000001", "/config/automation/trace/1700000000001?run_id=r1",
        "/config/script/edit/new", "/config/scene/edit/new",
        "/config/blueprint/edit/homeassistant/motion_light.yaml",
        "/config/automation/dashboard?blueprint=homeassistant%2Fmotion_light.yaml", "/hacs",
    ]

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
