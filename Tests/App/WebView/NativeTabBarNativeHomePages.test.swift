@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The native tab bar with the App Labs native home on: the app's own pages in its tabs, the avatar
/// menu's entries for them, and a More page that grows out of its row.
@MainActor
@Suite(.sharedState)
struct NativeTabBarNativeHomePagesTests {
    @available(iOS 26, *)
    @Test func theTabsShowTheAppsOwnPages() async throws {
        let viewModel = NativeTabBarNativeHomeFixture.viewModel(suiteName: "NativeTabBarNativeHomePagesTests.tabs")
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

        // No frontend: the page waits for the server to say what it is, under the native home's bar.
        let drawn = await driver.waitUntil { !driver.views(of: UIActivityIndicatorView.self).isEmpty }
        #expect(drawn)
        #expect(viewModel.isNativeHome)
    }

    @available(iOS 26, *)
    @Test func theAvatarMenuOffersSettingsTheDebugMenuAndTheOtherServers() async throws {
        let coordinator = MockAppCoordinator()
        let other = ServerFixture.withRemoteConnection
        let viewModel = NativeTabBarNativeHomeFixture.viewModel(
            suiteName: "NativeTabBarNativeHomePagesTests.menu",
            additionalServers: [other],
            coordinator: coordinator
        )
        let profile = try #require(viewModel.profileItem)
        let presenter = AppSettingsPresenter()
        presenter.isSheetPresented = false
        let configuration = NativeHomeConfiguration.shared
        defer { configuration.isPresented = false }
        let driver = await SwiftUIScreenDriver.show(
            Menu {
                NativeTabBarProfileMenuItems(viewModel: viewModel, profile: profile, isInNativeHome: true)
            } label: {
                Text("Profile")
            }
            .environment(\.appSettingsPresenter, presenter),
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }
        let menu = try #require(driver.menuButtonsInViewOrder.first)

        let titles = await driver.menuItemTitles(of: menu)
        #expect(titles.contains(L10n.TabBar.More.editProfile))
        #expect(titles.contains(L10n.Mac.Sidebar.settings))
        #expect(titles.contains(L10n.NativeHome.Debug.configuration))
        #expect(titles.contains(other.info.name))

        await #expect(driver.chooseMenuItem(L10n.Mac.Sidebar.settings, in: menu))
        #expect(presenter.isSheetPresented)

        await #expect(driver.chooseMenuItem(L10n.NativeHome.Debug.configuration, in: menu))
        #expect(configuration.isPresented)

        await #expect(driver.chooseMenuItem(other.info.name, in: menu))
        let opened = await driver.waitUntil { !coordinator.openedServers.isEmpty }
        #expect(opened)
        #expect(coordinator.openedServers.map(\.identifier) == [other.identifier])
    }

    @available(iOS 26, *)
    @Test func aMorePageGrowsOutOfItsRow() async throws {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarNativeHomePagesTests.zoom")
        let page = try #require(viewModel.moreItems.first { $0.sidebarItem != nil })
        let driver = await SwiftUIScreenDriver.show(
            ZoomHost(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }

        let path = try #require(page.sidebarItem?.navigationPath)
        viewModel.overlayState.currentPath = path
        viewModel.open(page)
        viewModel.overlayState.currentPath = path
        let presented = await driver.waitUntil { driver.host.presentedViewController != nil }

        #expect(presented)
        #expect(viewModel.itemId(forPath: viewModel.morePage.address) != nil)
    }

    /// The More page's cover in a screen that names the transitions' namespace, as the app's does.
    @available(iOS 26, *)
    private struct ZoomHost: View {
        @Namespace private var namespace
        let viewModel: NativeTabBarViewModel

        var body: some View {
            Color.clear
                .modifier(NativeTabBarMorePageCover(viewModel: viewModel, isNativeHome: true))
                .environment(\.serverSelectionNamespace, namespace)
        }
    }
}
