import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Lays out each kind of page the native home shows for an address, which is what draws the page
/// the app has for it rather than only finding where the address leads.
///
/// `.sharedState`: the pages read the server from their own tasks, which see the shared `Current`
/// the stub server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeHomeBuiltInPagesRenderTests {
    @Test(arguments: [
        "/energy",
        "/map",
        "/todo",
        "/calendar",
        "/media-browser/browser",
        "/profile/general",
        "/history",
        "/logbook",
    ])
    func aBuiltInPageIsDrawnByTheApp(address: String) async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let driver = await show(viewModel: viewModel, address: address, title: "Page")
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(!labels.contains(L10n.NativeHome.Unavailable.Page.message))
        #expect(viewModel.location(forAddress: address) != nil)
    }

    @Test func aPageTheAppDoesNotDrawIsNamed() async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let driver = await show(viewModel: viewModel, address: "/config/zones", title: "Zones")
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains { $0.contains(L10n.NativeHome.Unavailable.Page.message) })
    }

    @Test func aPageWaitsForTheServerToSayWhatItIs() async throws {
        NativeHomeStubServer.install()
        let viewModel = try NativeHomeViewModel(server: #require(Current.servers.all.first))
        let driver = await show(viewModel: viewModel, address: "/config/zones", title: "Zones")
        defer { driver.close() }

        #expect(!viewModel.knowsThePages)
        #expect(!driver.views(of: UIActivityIndicatorView.self).isEmpty)
    }

    @Test func aDashboardIsReadWhenItsPageOpensAndNamedWhenItCannotBeDrawn() async throws {
        let home = NativeHomeStubServer.homeReply()
        let stub = NativeHomeStubServer.install { request in
            request.type.command == "lovelace/config"
                ? HAData(value: ["strategy": ["type": "custom:unknown"]])
                : home(request)
        }
        let viewModel = await stub.loadedViewModel()
        let driver = await show(viewModel: viewModel, address: "/rooms", title: "Rooms")
        defer { driver.close() }

        let answered = await driver.waitUntil { viewModel.answeredDashboards.contains("rooms") }
        #expect(answered)
        #expect(!stub.sent("lovelace/config").isEmpty)
        let labels = await driver.accessibilityLabels()
        #expect(labels.contains { $0.contains(L10n.NativeHome.Unavailable.Page.strategyDashboard) })
    }

    @Test func aDashboardCardByCardIsDrawn() async throws {
        let home = NativeHomeStubServer.homeReply()
        let stub = NativeHomeStubServer.install { request in
            request.type.command == "lovelace/config"
                ? HAData(value: ["views": [["title": "Kitchen", "cards": [[String: Any]]()]]])
                : home(request)
        }
        let viewModel = await stub.loadedViewModel()
        let driver = await show(viewModel: viewModel, address: "/rooms", title: "Rooms")
        defer { driver.close() }

        let loaded = await driver.waitUntil { viewModel.isDashboardLoaded(urlPath: "rooms") }
        #expect(loaded)
    }

    private func show(viewModel: NativeHomeViewModel, address: String, title: String) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(
            NativeHomePage(viewModel: viewModel, address: address, title: title) {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("Bar item")
                }
            },
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
    }
}
