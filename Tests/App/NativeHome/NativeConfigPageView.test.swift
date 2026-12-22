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
    /// Every page the app draws, the ones with an id among them.
    private static var pages: [NativeConfigPage] {
        NativeConfigPage.fixedPages.map(\.page) + [.area("kitchen"), .device("hue"), .integration("hue")]
    }

    @Test func everyPageIsDrawnByItsOwnView() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        var kinds: Set<String> = []

        for page in Self.pages {
            let body = NativeConfigPageView(viewModel: viewModel, page: page).body
            kinds.insert(String(describing: type(of: body)))
        }

        #expect(kinds == ["AnyView"])
        #expect(Self.pages.count == NativeConfigPage.fixedPages.count + 3)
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
            NativeHomeDestinationView(viewModel: viewModel, route: NativeConfigPage.areas.route, isHomeRoot: false) {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("Bar item")
                }
            },
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }

        #expect(NativeConfigPage(route: NativeConfigPage.areas.route) == .areas)
        #expect(!driver.views(of: UIView.self).isEmpty)
    }

    @Test func aRowLeadsToThePageTheAppDrawsAndNoOther() async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        var destinations: [String: Bool] = [:]
        let driver = await SwiftUIScreenDriver.show(
            DestinationProbe(paths: ["/config/logs", "/config/cloud"]) { destinations[$0] = $1 }
                .modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }

        #expect(destinations == ["/config/logs": true, "/config/cloud": false])
    }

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
