import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// `.sharedState`: the tap test swaps `URLOpener.shared`, and the snapshots draw into the key window.
@MainActor
@Suite(.sharedState)
struct ServerAlertsViewTests {
    private enum TestError: Error {
        case offline
    }

    private static let alerts = [
        with(ServerAlert.sample(id: "orjson")) {
            $0.core = .init(min: nil, max: Version(major: 2026, minor: 12, patch: 1))
        },
        ServerAlert.sample(
            id: "custom-components",
            message: "Your version of Home Assistant does not protect against a recently discovered vulnerability in custom components.",
            day: 1
        ),
    ]

    /// The server the first alert's Core versions cover, so its row carries a badge.
    private static let home = FakeServerManager().add(identifier: "home", serverInfo: with(ServerInfo.fake()) {
        $0.remoteName = "Home"
        $0.version = Version(major: 2026, minor: 12, patch: 0)
    })

    private func loaded(_ fetch: @escaping () async throws -> [ServerAlert]) async -> ServerAlertsViewModel {
        let viewModel = ServerAlertsViewModel(fetch: fetch, servers: { [Self.home] })
        await viewModel.load()
        return viewModel
    }

    @Test func testServerAlertsList() async {
        let viewModel = await loaded { Self.alerts }
        assertLightDarkSnapshots(
            of: NavigationView { ServerAlertsView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    @Test func testServerAlertsEmpty() async {
        let viewModel = await loaded { [] }
        assertLightDarkSnapshots(
            of: NavigationView { ServerAlertsView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    @Test func testServerAlertsLoadFailure() async {
        let viewModel = await loaded { throw TestError.offline }
        assertLightDarkSnapshots(
            of: NavigationView { ServerAlertsView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    /// Before the list arrives the screen shows a spinner.
    @Test func showsASpinnerWhileLoading() async {
        let driver = await SwiftUIScreenDriver.show(ServerAlertsView(viewModel: ServerAlertsViewModel(fetch: {
            try await Task.sleep(nanoseconds: 60_000_000_000)
            return []
        })))
        defer { driver.close() }
        #expect(!driver.views(of: UIActivityIndicatorView.self).isEmpty)
    }

    @Test func tappingAnAlertOpensItsLink() async {
        let previousOpener = URLOpener.shared
        let opener = MockURLOpener()
        URLOpener.shared = opener
        defer { URLOpener.shared = previousOpener }

        let driver = await SwiftUIScreenDriver.show(ServerAlertsView(viewModel: ServerAlertsViewModel(fetch: {
            Self.alerts
        }, servers: { [Self.home] })))
        defer { driver.close() }
        let listed = await driver.waitUntil { driver.rowCount(inSection: 1) == Self.alerts.count }
        #expect(listed)

        await driver.tapRow(IndexPath(row: 0, section: 1))

        #expect(opener.openedURLs.map(\.url) == [Self.alerts[0].url])
    }
}
