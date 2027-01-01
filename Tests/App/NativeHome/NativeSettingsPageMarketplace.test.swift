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
    private func viewModel(
        isAdmin: Bool = true,
        hasMarketplace: Bool = true,
        categories: [String: String] = [:]
    ) async -> NativeHomeViewModel {
        let home = NativeHomeStubServer.homeReply(
            isAdmin: isAdmin,
            components: hasMarketplace ? ["conversation", "marketplace"] : ["conversation"]
        )
        return await NativeHomeStubServer.install(reply: { request in
            switch request.type.command {
            case "marketplace/info":
                HAData(value: ["categories": ["theme"], "stage": "running", "warning_accepted": true])
            case "frontend/get_translations" where request.data["category"] as? String == "integration_category":
                HAData(value: ["resources": categories])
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
        for _ in 0 ..< 150 where !isShown {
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
        let words = NativeMarketplaceWords()
        let unnamed = words.current
        #expect(words.current === unnamed)
        #expect(unnamed.integrationCategoryName("energy") == nil)
        #expect(words.name([.integrationCategory: Self.categories, .integrationConnectivity: Self.connectivity]))

        // New words, which the list of a page that shows the old ones is made again for.
        #expect(words.current !== unnamed)
        #expect(words.current.integrationCategoryName("energy") == "Energie")
        #expect(words.current.integrationCategoryName("energy.solar") == "Zon")
        #expect(words.current.integrationCategoryName("energy.wind") == nil)
        #expect(words.current.connectivityName("zigbee") == "Zigbee")
        #expect(words.current.connectivityName("cloud") == nil)
    }

    @Test func whatTheServerDoesNotAnswerForKeepsItsNames() {
        let words = NativeMarketplaceWords()
        #expect(words.name([.integrationCategory: Self.categories, .integrationConnectivity: Self.connectivity]))
        let named = words.current

        #expect(!words.name([:]))
        #expect(!words.name([.integrationCategory: Self.categories]))
        #expect(words.current === named)
        #expect(words.name([.integrationCategory: [:]]))
        #expect(words.current.integrationCategoryName("energy") == nil)
        #expect(words.current.connectivityName("zigbee") == "Zigbee")
    }

    /// In the user's language, and not the server's.
    @Test func whatTheServerRefusesIsSaidByItsTranslations() {
        let words = NativeMarketplaceWords()
        let key = "component.marketplace.exceptions.rate_limited.message"
        #expect(words.current.translatedError(key, [:]) == nil)
        #expect(words.name([.exceptions: [key: "GitHub laat je weer toe om {time}"]]))
        #expect(words.current.translatedError(key, ["time": "10:00"]) == "GitHub laat je weer toe om 10:00")
    }

    @Test func theKeysShownInPlaceOfTheWordsMakeThemAgain() {
        let words = NativeMarketplaceWords()
        let shown = words.words(showingTranslationKeys: false)
        #expect(words.words(showingTranslationKeys: true) !== shown)
    }

    @Test func eachServerHasItsOwnNames() async {
        // One after the other: the stub of the second takes the place of the first's.
        let dutch = await viewModel(categories: Self.categories)
        await dutch.loadMarketplaceWords()
        let silent = await viewModel()
        await silent.loadMarketplaceWords()
        #expect(dutch.marketplaceWords.current.integrationCategoryName("energy") == "Energie")
        #expect(silent.marketplaceWords.current.integrationCategoryName("energy") == nil)
    }

    private static let categories = [
        "component.homeassistant.integration_category.energy.name": "Energie",
        "component.homeassistant.integration_category.energy.subcategory.solar.name": "Zon",
    ]
    private static let connectivity = ["component.homeassistant.integration_connectivity.zigbee.name": "Zigbee"]
}
