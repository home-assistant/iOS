@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The native home's search as the tab bar's search tab: what it finds of the sidebar, and the tab
/// it leaves for when a result opens a page.
@MainActor
@Suite(.sharedState)
struct NativeTabBarNativeHomeSearchTests {
    @available(iOS 26, *)
    @Test func theSearchFindsTheSidebarsPagesButNotTheProfile() {
        let viewModel = NativeTabBarNativeHomeFixture.viewModel(suiteName: "NativeTabBarNativeHomeSearchTests.items")

        let items = viewModel.nativeHome.sidebarSearchItems()

        let energy = items.first { $0.title == "Energy" }
        #expect(energy?.kind == .page)
        #expect(energy?.keywords.contains { $0.contains("energy") } == true)
        #expect(!items.contains { $0.title == "Profile" })
    }

    @available(iOS 26, *)
    @Test func leavingTheSearchGoesBackToTheTabItWasOpenedFrom() throws {
        let viewModel = NativeTabBarNativeHomeFixture.viewModel(suiteName: "NativeTabBarNativeHomeSearchTests.back")
        let tab = try #require(viewModel.regularTabItems.last?.tab)
        viewModel.didSelect(tab)
        viewModel.didSelect(.search)
        #expect(viewModel.selection == .search)

        viewModel.leaveSearch()

        #expect(viewModel.selection == tab)
    }

    @available(iOS 26, *)
    @Test func leavingTheSearchOpenedFirstGoesToTheFirstTab() throws {
        let viewModel = NativeTabBarNativeHomeFixture.viewModel(suiteName: "NativeTabBarNativeHomeSearchTests.first")
        let first = try #require(viewModel.tabItems.first?.sidebarItem)
        viewModel.didSelect(.search)
        #expect(viewModel.selection == .search)

        viewModel.leaveSearch()

        #expect(viewModel.selection == .panel(id: first.id))
    }

    @available(iOS 26, *)
    @Test func theSearchTabStaysUpOverNewsOfThePageItWasOpenedFrom() async throws {
        let viewModel = NativeTabBarNativeHomeFixture.viewModel(suiteName: "NativeTabBarNativeHomeSearchTests.stays")
        let item = try #require(viewModel.regularTabItems.last)
        let path = try #require(item.sidebarItem?.navigationPath)
        try await Task.sleep(for: .milliseconds(100))
        viewModel.didSelect(item.tab)
        try await Task.sleep(for: .milliseconds(100))
        viewModel.didSelect(.search)

        viewModel.overlayState.currentPath = path
        try await Task.sleep(for: .milliseconds(200))

        #expect(viewModel.itemId(forPath: path) == item.sidebarItem?.id)
        #expect(viewModel.selection == .search)
    }

    @available(iOS 26, *)
    @Test func theSearchTabIsTheAppsOwnSearch() async throws {
        let viewModel = NativeTabBarNativeHomeFixture.viewModel(suiteName: "NativeTabBarNativeHomeSearchTests.tab")
        try #require(viewModel.searchRoleItem?.kind == .search)
        let driver = await SwiftUIScreenDriver.show(
            NativeTabBarContainerView(
                viewModel: viewModel,
                nativeHome: NativeHomeState(isEnabled: true),
                webViewController: nil,
                frontendOpacity: 1,
                frontendIgnoredSafeAreaEdges: .all,
                onNeedsWebViewController: {}
            ),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        viewModel.didSelect(.search)

        let shown = await driver.waitUntil {
            driver.views(of: UINavigationBar.self)
                .contains { $0.topItem?.title == FrontendStrings.uiComponentsDataTableSearch }
        }
        #expect(shown)
    }
}
