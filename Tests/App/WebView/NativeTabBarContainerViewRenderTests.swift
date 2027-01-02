import HADashboardUIKit
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Lays the App Labs tab bar out in a window of its own and watches the bar UIKit draws for it, which is
/// what shows the visibility modifiers reaching the screen rather than only the view model's flag.
@MainActor
@Suite(.sharedState)
struct NativeTabBarContainerViewRenderTests {
    @available(iOS 26, *)
    @Test("The bar leaves the screen while the more-info dialog is up and returns when it closes")
    func theBarFollowsTheMoreInfoDialog() async throws {
        let overlayState = WebFrontendOverlayState()
        let viewModel = NativeTabBarViewModel.preview(
            overlayState: overlayState,
            suiteName: "NativeTabBarContainerViewRenderTests.moreInfo"
        )
        let controller = UIHostingController(rootView: NativeTabBarContainerView(
            viewModel: viewModel,
            webViewController: nil,
            frontendOpacity: 1,
            frontendIgnoredSafeAreaEdges: .all,
            onNeedsWebViewController: {}
        ))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        controller.view.layoutIfNeeded()

        try await settle(window, until: { Self.isTabBarOnScreen(in: $0) })
        #expect(Self.isTabBarOnScreen(in: window))

        overlayState.isMoreInfoDialogOpen = true
        try await settle(window, until: { !Self.isTabBarOnScreen(in: $0) })
        #expect(viewModel.isTabBarHidden)
        #expect(!Self.isTabBarOnScreen(in: window))

        overlayState.isMoreInfoDialogOpen = false
        try await settle(window, until: { Self.isTabBarOnScreen(in: $0) })
        #expect(!viewModel.isTabBarHidden)
        #expect(Self.isTabBarOnScreen(in: window))
    }

    @available(iOS 26, *)
    @Test("Customizing the bar opens its sheet over the tabs and closing it takes it down")
    func customizingOpensTheCustomizeSheet() async throws {
        let viewModel = NativeTabBarViewModel.preview(
            overlayState: WebFrontendOverlayState(),
            suiteName: "NativeTabBarContainerViewRenderTests.customize"
        )
        let controller = UIHostingController(rootView: NativeTabBarContainerView(
            viewModel: viewModel,
            webViewController: nil,
            frontendOpacity: 1,
            frontendIgnoredSafeAreaEdges: .all,
            onNeedsWebViewController: {}
        ))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            controller.dismiss(animated: false)
            window.isHidden = true
            window.rootViewController = nil
        }
        controller.view.layoutIfNeeded()

        viewModel.showsCustomize = true
        try await settle(window, until: { _ in controller.presentedViewController != nil })
        #expect(controller.presentedViewController != nil)
        // The way out is at the leading edge, as on the app's other sheets.
        try await settle(window, until: { _ in !Self.leadingItems(ofSheetOver: controller).isEmpty })
        #expect(Self.leadingItems(ofSheetOver: controller).count == 1)

        viewModel.showsCustomize = false
        try await settle(window, until: { _ in controller.presentedViewController == nil })
        #expect(controller.presentedViewController == nil)
    }

    @available(iOS 26, *)
    @Test("The bell opens the app's own notifications over the tabs, and closing them takes them down")
    func theBellOpensTheNotificationsOverTheTabs() async throws {
        let viewModel = NativeTabBarViewModel.preview(
            overlayState: WebFrontendOverlayState(),
            suiteName: "NativeTabBarContainerViewRenderTests.notifications"
        )
        let controller = UIHostingController(rootView: NativeTabBarContainerView(
            viewModel: viewModel,
            webViewController: nil,
            frontendOpacity: 1,
            frontendIgnoredSafeAreaEdges: .all,
            onNeedsWebViewController: {}
        ))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            controller.dismiss(animated: false)
            window.isHidden = true
            window.rootViewController = nil
        }
        controller.view.layoutIfNeeded()
        let bell = try #require(viewModel.notificationsItem)

        viewModel.open(bell)
        try await settle(window, until: { _ in controller.presentedViewController != nil })
        #expect(controller.presentedViewController != nil)
        // The way out is at the leading edge, as on the app's other sheets.
        try await settle(window, until: { _ in !Self.leadingItems(ofSheetOver: controller).isEmpty })
        #expect(Self.leadingItems(ofSheetOver: controller).count == 1)

        viewModel.showsNotifications = false
        try await settle(window, until: { _ in controller.presentedViewController == nil })
        #expect(controller.presentedViewController == nil)
    }

    @available(iOS 26, *)
    @Test("An Assist tab in the last slot takes the bar's search position")
    func anAssistTabInTheLastSlotTakesTheSearchPosition() async throws {
        let viewModel = NativeTabBarViewModel.preview(
            overlayState: WebFrontendOverlayState(),
            suiteName: "NativeTabBarContainerViewRenderTests.assistTab"
        )
        let allItems = { viewModel.tabItems + viewModel.moreItems + viewModel.hiddenItems }
        for _ in 0 ..< 100 where !allItems().contains(where: { $0.kind == .assist }) {
            try await Task.sleep(for: .milliseconds(20))
        }
        if let hidden = viewModel.hiddenItems.first(where: { $0.kind == .assist }) {
            viewModel.show(hidden)
        }
        let added = try #require((viewModel.tabItems + viewModel.moreItems).firstIndex { $0.kind == .assist })
        viewModel.moveItems(fromOffsets: IndexSet(integer: added), toOffset: NativeTabBarViewModel.maximumTabs - 1)
        try #require(viewModel.searchRoleItem?.kind == .assist)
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
        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(L10n.TabBar.Item.assist))
    }

    @available(iOS 26, *)
    @Test("The native home's bar follows its own theme, the web frontend's the colour the frontend reports")
    func theTintFollowsWhatDrawsThePages() {
        let reported = Color(red: 1, green: 0, blue: 0)
        let theme = StubFrontendThemeProvider()
        theme.set(reported, for: .primaryColor)
        Current.frontendTheme = { theme }

        let native = NativeTabBarNativeHomeFixture.viewModel(suiteName: "NativeTabBarContainerViewRenderTests.tint")
        let web = NativeTabBarNativeHomeFixture.viewModel(
            suiteName: "NativeTabBarContainerViewRenderTests.webTint",
            isNativeHome: false
        )

        let environment = EnvironmentValues()
        #expect(native.pageTint.resolve(in: environment) == Color.haPrimary.resolve(in: environment))
        #expect(web.pageTint == reported)
    }

    @available(iOS 26, *)
    @Test("A page opened from the More list stays open when the theme changes, and opens again once closed")
    func aThemeChangeLeavesTheOpenPageOpen() async throws {
        let viewModel = NativeTabBarNativeHomeFixture.viewModel(
            suiteName: "NativeTabBarContainerViewRenderTests.theme"
        )
        let page = try #require(viewModel.moreItems.first { $0.sidebarItem != nil })
        let controller = UIHostingController(rootView: NativeTabBarContainerView(
            viewModel: viewModel,
            nativeHome: NativeHomeState(isEnabled: true),
            webViewController: nil,
            frontendOpacity: 1,
            frontendIgnoredSafeAreaEdges: .all,
            onNeedsWebViewController: {}
        ))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            controller.dismiss(animated: false)
            window.isHidden = true
            window.rootViewController = nil
            viewModel.nativeHome.stop()
            viewModel.nativeHome.draw(in: nil)
        }
        controller.view.layoutIfNeeded()
        // The view model hears the frontend's first path on the next main-queue turn and selects its tab.
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
        viewModel.open(page)
        try await settle(window, until: { _ in controller.presentedViewController != nil })
        let presented = try #require(controller.presentedViewController)

        viewModel.nativeHome.draw(in: HAThemePalette(
            id: "red",
            light: ["primary-color": HAThemeRGBA(red: 1, green: 0, blue: 0)],
            dark: [:]
        ))
        // Taking the page down is animated, so it is given the time to happen.
        try await settle(window, until: { _ in !viewModel.isShowingMorePage })

        #expect(controller.presentedViewController === presented)
        #expect(!presented.isBeingDismissed)
        #expect(viewModel.isShowingMorePage)

        viewModel.closeMorePage()
        try await settle(window, until: { _ in controller.presentedViewController == nil })
        #expect(controller.presentedViewController == nil)

        viewModel.open(page)
        try await settle(window, until: { _ in controller.presentedViewController != nil })
        #expect(controller.presentedViewController != nil)
    }

    /// Whether the bar is somewhere the user could see it: in the window, drawn, and not slid off its bottom.
    private static func isTabBarOnScreen(in window: UIWindow) -> Bool {
        guard let tabBar = NativeTabBarButtonLocator.tabBar(in: window), tabBar.window === window,
              !tabBar.isHidden, tabBar.alpha > 0 else { return false }
        return tabBar.convert(tabBar.bounds, to: window).minY < window.bounds.height
    }

    @available(iOS 26, *)
    private static func leadingItems(ofSheetOver controller: UIViewController) -> [UIBarButtonItem] {
        func navigation(in controller: UIViewController) -> UINavigationController? {
            (controller as? UINavigationController)
                ?? controller.children.lazy.compactMap { navigation(in: $0) }.first
        }
        let sheet = controller.presentedViewController.flatMap { navigation(in: $0) }
        return sheet?.topViewController?.navigationItem.leadingItemGroups.flatMap(\.barButtonItems) ?? []
    }

    /// The flag crosses to the view model on the next main-queue turn and the bar animates out, so the
    /// window is given a moment to catch up before the state is read.
    private func settle(_ window: UIWindow, until condition: (UIWindow) -> Bool) async throws {
        for _ in 0 ..< 100 where !condition(window) {
            try await Task.sleep(for: .milliseconds(20))
            window.rootViewController?.view.layoutIfNeeded()
        }
    }
}
