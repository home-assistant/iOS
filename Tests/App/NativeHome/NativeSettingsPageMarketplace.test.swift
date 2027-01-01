import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The Marketplace's pages in the app: each address leads to one, they are an administrator's, and the server
/// names what the list is narrowed down to.
///
/// `.sharedState`: the pages read the server from their own tasks, which see the shared `Current` the stub
/// server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeSettingsPageMarketplaceTests {
    private func viewModel(isAdmin: Bool = true, hasMarketplace: Bool = true) async -> NativeHomeViewModel {
        let home = NativeHomeStubServer.homeReply(
            isAdmin: isAdmin,
            components: hasMarketplace ? ["conversation", "marketplace"] : ["conversation"]
        )
        return await NativeHomeStubServer.install(reply: { request in
            switch request.type.command {
            case "marketplace/info":
                HAData(value: ["categories": ["theme"], "stage": "running", "warning_accepted": true])
            case "marketplace/repositories/list":
                HAData(value: [["id": "1", "full_name": "a/night", "name": "Night", "category": "theme"]])
            default:
                home(request)
            }
        }, subscriptions: { request in
            // The server says how the Marketplace's entry is, and the pages read it once it is loaded.
            request.type.command == "config_entries/subscribe" ? (.success(.empty), [HAData(value: [[
                "type": NSNull(),
                "entry": ["entry_id": "marketplace", "domain": "marketplace", "state": "loaded"],
            ]])]) : (nil, [])
        }).loadedViewModel()
    }

    @Test(arguments: [
        ("/marketplace", MarketplaceRoute.browse(nil)),
        ("/marketplace/discover", .discover),
        ("/marketplace/installed", .installed(nil)),
        ("/marketplace/repository/42", .repository(id: "42")),
        ("/marketplace/repositories", .customRepositories),
        ("/marketplace/repository?owner=a&repository=b", .linkedRepository(fullName: "a/b", type: nil)),
    ])
    func anAddressLeadsToItsPageAndBack(address: String, route: MarketplaceRoute) throws {
        let page = try #require(NativeSettingsPage(address: address))
        #expect(page == .marketplace(route))
        #expect(page.route.hasPrefix(NativeSettingsPage.marketplaceRoutePrefix))
        #expect(NativeSettingsPage(route: page.route) == page)
        #expect(NativeSettingsPage(address: page.address) == page)
    }

    @Test func thePageShowsWhatTheServerLists() async {
        let viewModel = await viewModel()
        let driver = await SwiftUIScreenDriver.show(
            NativeSettingsPageView(viewModel: viewModel, page: .marketplace(.browse(nil)))
                .nativeHomeEnvironment(viewModel),
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }
        // Without a scene, a list that takes the place of a spinner is not drawn.
        driver.window.windowScene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        driver.window.layer.speed = 100

        var isShown = false
        for _ in 0 ..< 50 where !isShown {
            try? await Task.sleep(for: .milliseconds(200))
            isShown = await driver.accessibilityLabels().contains { $0.contains("Night") }
        }
        #expect(isShown)
    }

    @Test func nothingIsSentForWhoeverIsNoAdministratorOrWithoutTheMarketplace() async {
        for viewModel in await [viewModel(isAdmin: false), viewModel(hasMarketplace: false)] {
            let answer = await viewModel.marketplace(.info)
            #expect(answer == .failure(MarketplaceServerError(code: .notLoaded)))
            var messages = 0
            for await _ in viewModel.marketplaceEvents(.config) {
                messages += 1
            }
            #expect(messages == 0)
        }
    }

    @Test func theServerNamesTheCategoriesAndTheWaysToConnect() {
        let words = NativeHomeWords.words(showingTranslationKeys: false).marketplace
        NativeHomeWords.nameMarketplaceFilters(in: [
            "component.homeassistant.integration_category.energy.name": "Energie",
            "component.homeassistant.integration_category.energy.subcategory.solar.name": "Zon",
            "component.homeassistant.integration_connectivity.zigbee.name": "Zigbee",
        ])
        #expect(words.integrationCategoryName("energy") == "Energie")
        #expect(words.integrationCategoryName("energy.solar") == "Zon")
        #expect(words.integrationCategoryName("energy.wind") == nil)
        #expect(words.connectivityName("zigbee") == "Zigbee")
        #expect(words.connectivityName("cloud") == nil)
        // No answer changes nothing.
        NativeHomeWords.nameMarketplaceFilters(in: [:])
        #expect(words.connectivityName("zigbee") == "Zigbee")
    }
}
