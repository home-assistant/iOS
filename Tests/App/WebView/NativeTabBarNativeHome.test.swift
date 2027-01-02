import HADesignSystemKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// With the App Labs native home switched on, the tab bar's tabs, its More list's pages and the
/// frontend screen are the app's own pages, with no web view anywhere; switched off, the web
/// frontend comes back.
///
/// `.sharedState`: switches the App Labs feature on and off in the database, which every
/// `NativeHomeState.shared` follower in the process sees, and draws in windows of its own.
@MainActor
@Suite(.sharedState)
struct NativeTabBarNativeHomeTests {
    @available(iOS 26, *)
    @Test func theTabsAndTheMoreListsPagesAreTheAppsOwn() async throws {
        try await withNativeHome {
            let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarNativeHomeTests.tabs")
            #expect(viewModel.isNativeHome)
            defer { viewModel.nativeHome.stop() }
            let driver = await SwiftUIScreenDriver.show(
                NativeTabBarContainerView(
                    viewModel: viewModel,
                    webViewController: nil,
                    frontendOpacity: 1,
                    frontendIgnoredSafeAreaEdges: .all,
                    onNeedsWebViewController: {}
                ),
                size: CGSize(width: 390, height: 844),
                inNavigationStack: false
            )
            defer { driver.close() }
            let shown = await driver.waitUntil { NativeTabBarButtonLocator.tabBar(in: driver.window) != nil }
            #expect(shown)

            // The bar's items follow the layout into the native home's own bar.
            viewModel.usesVerticalBar = true
            #expect(viewModel.nativeHome.usesVerticalBar)
            viewModel.usesVerticalBar = false
            #expect(!viewModel.nativeHome.usesVerticalBar)

            // A page opened from More is the app's own, named after its entry.
            let entry = try #require(viewModel.moreItems.compactMap(\.sidebarItem).first)
            viewModel.open(entry)
            #expect(viewModel.moreShowsFrontend)
            // The app's own pages say where the app is, as the native home's router does.
            viewModel.overlayState.currentPath = entry.navigationPath
            let page = await driver.waitUntil(timeout: 15) {
                viewModel.morePage.title == entry.title
                    && driver.views(of: UINavigationBar.self).contains { $0.topItem?.title == entry.title }
            }
            #expect(page, "\(viewModel.morePage)")
        }
    }

    /// Holding the bar opens its customization, and without the native home the theme the server
    /// has no longer reaches the app.
    @available(iOS 26, *)
    @Test func holdingTheBarCustomizesItAndSwitchingTheNativeHomeOffTakesItsThemeAway() async throws {
        try await withNativeHome {
            let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarNativeHomeTests.customize")
            let previousTheme = HAThemeStore.current
            defer {
                viewModel.nativeHome.stop()
                viewModel.nativeHome.draw(in: previousTheme)
            }
            let driver = await SwiftUIScreenDriver.show(
                NativeTabBarContainerView(
                    viewModel: viewModel,
                    webViewController: nil,
                    frontendOpacity: 1,
                    frontendIgnoredSafeAreaEdges: .all,
                    onNeedsWebViewController: {}
                ),
                size: CGSize(width: 390, height: 844),
                inNavigationStack: false
            )
            defer {
                driver.host.dismiss(animated: false)
                driver.close()
            }
            let installed = await driver.waitUntil {
                !driver.views(of: NativeTabBarLongPressInstaller.InstallerView.self).isEmpty
            }
            try #require(installed)
            driver.views(of: NativeTabBarLongPressInstaller.InstallerView.self).first?.handle(state: .began)
            #expect(viewModel.showsCustomize)
            viewModel.showsCustomize = false

            viewModel.nativeHome.draw(in: HAThemePalette(
                id: "red",
                light: ["primary-color": HAThemeRGBA(red: 1, green: 0, blue: 0)],
                dark: [:]
            ))
            #expect(HAThemeStore.current?.id == "red")

            Current.appLabs.setEnabled(false, featureId: AppLabsFeature.nativeHome.rawValue)
            let off = await driver.waitUntil { !viewModel.isNativeHome && HAThemeStore.current == nil }
            #expect(off)
        }
    }

    @Test func theMoreTabsPageIsWhereTheAppIs() {
        let overlayState = WebFrontendOverlayState()
        let viewModel = NativeTabBarViewModel.preview(
            overlayState: overlayState,
            suiteName: "NativeTabBarNativeHomeTests.morePage"
        )
        overlayState.currentPath = nil
        #expect(viewModel.morePage.address == nil)
        #expect(viewModel.morePage.title.isEmpty)

        overlayState.currentPath = "/garden/flowers"
        #expect(viewModel.morePage.address == "/garden/flowers")
        #expect(viewModel.morePage.title == "Garden")

        overlayState.currentPath = "/nowhere"
        #expect(viewModel.morePage.title == "/nowhere")
    }

    /// The router asks the bar whether a page is on screen: one is on a tab and when one was opened
    /// from the More tab's list, none while the list itself is up, where nothing would show what
    /// the router pushed over the page.
    @Test func theRouterIsToldWhetherAPageIsOnScreen() throws {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarNativeHomeTests.onScreen")
        defer { viewModel.nativeHome.stop() }
        let isPageOnScreen = try #require(viewModel.nativeHome.router.isPageOnScreen)
        let entry = try #require(viewModel.moreItems.compactMap(\.sidebarItem).first)

        viewModel.open(entry)
        #expect(viewModel.isShowingMorePage)
        #expect(isPageOnScreen())

        viewModel.closeMorePage()
        #expect(!viewModel.showsFrontend)
        #expect(!isPageOnScreen())

        let tab = try #require(viewModel.tabItems.first { $0.sidebarItem != nil })
        viewModel.didSelect(tab.tab)
        #expect(isPageOnScreen())
    }

    @Test func switchingTheNativeHomeOnAndOffSwapsTheFrontend() async throws {
        let tabBar = NativeTabBarViewModel.preview(suiteName: "NativeTabBarNativeHomeTests.switch")
        let frontendScreen = HomeAssistantViewModel(server: loopbackServer)
        #expect(!tabBar.isNativeHome)
        #expect(frontendScreen.nativeFrontend == nil)

        try await withNativeHome {
            let on = await waitUntil { tabBar.isNativeHome && frontendScreen.nativeFrontend != nil }
            #expect(on)
            #expect(frontendScreen.isNativeHome)
            #expect(frontendScreen.webViewController == nil)
        }
        let off = await waitUntil { !tabBar.isNativeHome && frontendScreen.nativeFrontend == nil }
        #expect(off)
    }

    @available(iOS 26, *)
    @Test func theFrontendScreenIsTheAppsOwnPagesAndOpensWhereTheAppWasClosed() async throws {
        try await withNativeHome {
            var frontends: [NativeHomeFrontend] = []
            var webViews = 0
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
            window.rootViewController = UIHostingController(rootView: HomeAssistantView(
                server: loopbackServer,
                initialPath: "/energy",
                onWebViewController: { _ in webViews += 1 },
                onNativeFrontend: { frontends.append($0) }
            ))
            window.isHidden = false
            defer {
                frontends.first?.viewModel.stop()
                window.isHidden = true
                window.rootViewController = nil
            }
            let started = await waitUntil { frontends.count == 1 }
            try #require(started)
            let frontend = try #require(frontends.first)
            // The page it was closed on is not one the app draws: nothing is said of it.
            #expect(frontend.viewModel.router.unsupportedAction == nil)

            frontend.viewModel.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)
            frontend.navigateToRoot()
            #expect(frontend.viewModel.router.areaSheet == nil)
            // No web view is made while the native home is on.
            #expect(webViews == 0)
        }
    }

    /// The link is opened as soon as there is a frontend to open it in, before the server's pages are
    /// known, and the page the app was closed on waits for them too: the link is the one gone to.
    @Test func theLinkTheAppWasOpenedWithWinsOverThePageItWasClosedOn() async throws {
        try await withNativeHome {
            let dataSource = NativeHomeRouterDataSourceStub()
            dataSource.knowsThePages = false
            var moves: [String] = []
            var native: NativeHomeFrontend?
            let screen = HomeAssistantViewModel(
                server: loopbackServer,
                initialPath: "/lovelace/rooms",
                onNativeFrontend: { frontend in
                    native = frontend
                    frontend.viewModel.router.dataSource = dataSource
                    frontend.viewModel.router.onMove = { moves.append($0) }
                    frontend.open(address: "/lovelace/garden")
                }
            )
            let router = try #require(native?.viewModel.router)
            defer { native?.viewModel.stop() }

            dataSource.knowsThePages = true
            router.dashboardDidChange()
            let moved = await waitUntil { !moves.isEmpty }
            #expect(moved)
            #expect(moves == ["/lovelace/garden"])
            withExtendedLifetime(screen) {}
        }
    }

    /// The hinge sensors read a view on screen, and there is no web view's to read.
    @available(iOS 26, *)
    @Test func theHingeIsReadWithoutAWebView() async throws {
        try await withNativeHome {
            var frontends: [NativeHomeFrontend] = []
            let driver = await SwiftUIScreenDriver.show(
                HomeAssistantView(
                    server: loopbackServer,
                    initialPath: nil,
                    onWebViewController: { _ in },
                    onNativeFrontend: { frontends.append($0) }
                ),
                size: CGSize(width: 390, height: 844),
                inNavigationStack: false
            )
            defer {
                frontends.first?.viewModel.stop()
                driver.close()
            }
            let hasReader = await driver.waitUntil {
                driver.views(of: UIView.self).contains { String(describing: type(of: $0)).contains("HingeReader") }
            }
            #expect(hasReader)
        }
    }

    @Test func theNativeHomesConfigurationIsOfferedWhileItIsOn() async throws {
        try await withNativeHome {
            let driver = await SwiftUIScreenDriver.show(AppLabsView(features: [.nativeHome]))
            defer { driver.close() }
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains(L10n.Settings.AppLabs.NativeHome.configure))
        }
    }

    // MARK: - Helpers

    /// A server on a closed loopback port, so nothing the screen builds reaches a real instance.
    private var loopbackServer: Server {
        .fake { info in
            info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        }
    }

    private func withNativeHome(_ body: () async throws -> Void) async throws {
        let previousIsTestFlight = Current.isTestFlight
        let wasEnabled = Current.appLabs.isEnabled(featureId: AppLabsFeature.nativeHome.rawValue)
        let wasVisible = Current.appLabs.isEnabled(featureId: AppLabsFeature.nativeHomeVisibilityId)
        // The flags are kept in the tests' database, so a run that leaves them on breaks the next one.
        defer {
            Current.appLabs.setEnabled(wasEnabled, featureId: AppLabsFeature.nativeHome.rawValue)
            Current.appLabs.setEnabled(wasVisible, featureId: AppLabsFeature.nativeHomeVisibilityId)
            Current.isTestFlight = previousIsTestFlight
        }
        Current.isTestFlight = true
        Current.appLabs.setEnabled(true, featureId: AppLabsFeature.nativeHomeVisibilityId)
        Current.appLabs.setEnabled(true, featureId: AppLabsFeature.nativeHome.rawValue)
        let enabled = await waitUntil { NativeHomeState.shared.isEnabled }
        try #require(enabled)
        try await body()
        Current.appLabs.setEnabled(wasEnabled, featureId: AppLabsFeature.nativeHome.rawValue)
        _ = await waitUntil { NativeHomeState.shared.isEnabled == wasEnabled }
    }

    private func waitUntil(timeout: TimeInterval = 10, _ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline {
                return false
            }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return true
    }
}
