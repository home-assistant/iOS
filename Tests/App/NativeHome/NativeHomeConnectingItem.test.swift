import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The spinner in a tab's bar is there only while the server is being reached, among the items at
/// the end of the bar: nothing is kept for it before the title or the view picker.
///
/// `.sharedState`: installs a server in `Current`, swaps `Current.entityComponentIcons` and writes
/// the native home's cache file.
@Suite(.sharedState)
@MainActor
struct NativeHomeConnectingItemTests {
    @available(iOS 27.0, *)
    @Test func theSpinnerIsAtTheEndOfTheBarOnlyWhileTheServerIsBeingReached() async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub(installsAPI: true)
        let viewModel = NativeHomeViewModel(
            server: stub.server,
            connectionMonitor: NativeHomeConnectionMonitor(waitingDelay: .milliseconds(20), lostDelay: .seconds(60))
        )
        await viewModel.start()
        try #require(viewModel.connectionStatus == .connected)
        let driver = await SwiftUIScreenDriver.show(
            Color.clear.toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text(verbatim: "Picker")
                }
                NativeHomeConnectingItem(viewModel: viewModel)
                NativeHomeMenuItem(
                    viewModel: viewModel,
                    editTitle: "Edit dashboard",
                    onEdit: {},
                    notificationsSourceID: NativeHomeMenuItem.newNotificationsSourceID()
                )
            },
            size: CGSize(width: 390, height: 844)
        )
        defer {
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
            driver.close()
        }

        #expect(leadingItems(driver).count == 1)
        let trailing = trailingItems(driver).count
        #expect(trailing > 0)

        setConnection(.disconnected(reason: .disconnected), of: stub)
        let spins = await driver.waitUntil { trailingItems(driver).count == trailing + 1 }
        #expect(spins)
        #expect(viewModel.connectionStatus == .connecting)
        #expect(leadingItems(driver).count == 1)

        setConnection(.ready(version: "1.0-stub"), of: stub)
        let isGone = await driver.waitUntil { trailingItems(driver).count == trailing }
        #expect(isGone)
        #expect(viewModel.connectionStatus == .connected)
        #expect(leadingItems(driver).count == 1)
    }

    /// The tabs are tinted in the user's colour, which is not the spinner's.
    @available(iOS 27.0, *)
    @Test func theSpinnerKeepsTheSystemsColour() async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub(installsAPI: true)
        let viewModel = NativeHomeViewModel(
            server: stub.server,
            connectionMonitor: NativeHomeConnectionMonitor(waitingDelay: .milliseconds(20), lostDelay: .seconds(60))
        )
        await viewModel.start()
        let driver = await SwiftUIScreenDriver.show(
            NavigationStack {
                Color.clear.toolbar {
                    NativeHomeConnectingItem(viewModel: viewModel)
                }
            }
            .tint(.red),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer {
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
            driver.close()
        }
        setConnection(.disconnected(reason: .disconnected), of: stub)
        let spins = await driver.waitUntil { !driver.views(of: UIActivityIndicatorView.self).isEmpty }
        try #require(spins)
        let spinner = try #require(driver.views(of: UIActivityIndicatorView.self).first)
        // A grey, as red as it is blue.
        var red: CGFloat = 0, blue: CGFloat = 0
        spinner.color.resolvedColor(with: spinner.traitCollection).getRed(&red, green: nil, blue: &blue, alpha: nil)
        #expect(abs(red - blue) < 0.1)
    }

    /// A page opened from the More list covers the tabs, so it has a spinner of its own.
    @available(iOS 27.0, *)
    @Test func thePageOverTheMoreListHasTheSpinnerToo() async throws {
        try await withMorePage(address: "/home") { stub, _, driver in
            let hasItsBar = await driver.waitUntil { !leadingItems(driver).isEmpty }
            try #require(hasItsBar)
            let trailing = trailingItems(driver).count

            setConnection(.disconnected(reason: .disconnected), of: stub)
            let spins = await driver.waitUntil { trailingItems(driver).count == trailing + 1 }
            #expect(spins)

            setConnection(.ready(version: "1.0-stub"), of: stub)
            let isGone = await driver.waitUntil { trailingItems(driver).count == trailing }
            #expect(isGone)
        }
    }

    /// The way out is the first thing in the bar, before the menu of the page's views.
    @available(iOS 27.0, *)
    @Test func theWayOutOfThePageOverTheMoreListComesBeforeItsViews() async throws {
        let previousStyle = NativeHomeConfiguration.shared.viewPickerStyle
        NativeHomeConfiguration.shared.viewPickerStyle = .titleMenu
        defer { NativeHomeConfiguration.shared.viewPickerStyle = previousStyle }
        try await withMorePage(address: "/rooms", preloading: "rooms") { _, tabBar, driver in
            let hasBoth = await driver.waitUntil { leadingItems(driver).count == 2 }
            try #require(hasBoth)
            tabBar.open(MacSidebarItem(
                id: "rooms",
                kind: .panel(path: "/rooms"),
                title: "Rooms",
                icon: .material(.sofaIcon)
            ))
            try #require(tabBar.isShowingMorePage)

            let first = try #require(leadingItems(driver).first)
            let index = try #require(driver.barButtons.firstIndex { $0 === first })
            await driver.tapBarButton(index)

            let closes = await driver.waitUntil { !tabBar.isShowingMorePage }
            #expect(closes)
        }
    }

    /// A large title would push the way out to the other end of the bar.
    @available(iOS 27.0, *)
    @Test func theTitleOfThePageOverTheMoreListLeavesTheWayOutItsPlace() async throws {
        try await withMorePage(address: "/map") { _, _, driver in
            let hasItsBar = await driver.waitUntil { !leadingItems(driver).isEmpty }
            try #require(hasItsBar)
            let bar = driver.navigationController?.topViewController?.navigationItem
            #expect(bar?.largeTitleDisplayMode == .never)
        }
    }

    /// Assist's symbol is one of the app's own: without it the bar would have a button with nothing
    /// in it.
    @Test func assistsSymbolIsInTheAppsCatalogue() {
        #expect(UIImage(named: NativeHomeBarAction.assistSymbolName)?.isSymbolImage == true)
    }

    // MARK: - Helpers

    /// Shows the page over the More list with the app on `address`.
    @available(iOS 26, *)
    private func withMorePage(
        address: String,
        preloading dashboard: String? = nil,
        _ body: (NativeHomeServerStub, NativeTabBarViewModel, SwiftUIScreenDriver) async throws -> Void
    ) async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub(installsAPI: true)
        let suiteName = "NativeHomeConnectingItemTests.more"
        let userDefaults = try #require(UserDefaults(suiteName: suiteName))
        defer { userDefaults.removePersistentDomain(forName: suiteName) }
        let overlayState = WebFrontendOverlayState()
        overlayState.currentPath = address
        let tabBar = NativeTabBarViewModel(
            sidebar: MacSidebarViewModel(
                server: stub.server,
                overlayState: overlayState,
                snapshotStore: MacSidebarSnapshotStore(userDefaults: userDefaults)
            ),
            overlayState: overlayState,
            tabBarState: NativeTabBarState(),
            extrasStore: NativeTabBarExtrasStore(userDefaults: userDefaults),
            servers: { [server = stub.server] in [server] }
        )
        await tabBar.nativeHome.start()
        try #require(tabBar.nativeHome.connectionStatus == .connected)
        if let dashboard {
            await tabBar.nativeHome.loadDashboard(urlPath: dashboard)
        }
        let driver = await SwiftUIScreenDriver.show(
            NativeTabBarMorePage(viewModel: tabBar),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer {
            tabBar.nativeHome.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
            driver.close()
        }
        try await body(stub, tabBar, driver)
    }

    private func setConnection(_ state: HAConnectionState, of stub: NativeHomeServerStub) {
        stub.connection.state = state
        NotificationCenter.default.post(
            name: HAConnectionState.didTransitionToStateNotification,
            object: stub.connection
        )
    }

    private func leadingItems(_ driver: SwiftUIScreenDriver) -> [UIBarButtonItem] {
        driver.navigationController?.topViewController?.navigationItem.leadingItemGroups
            .flatMap(\.barButtonItems) ?? []
    }

    private func trailingItems(_ driver: SwiftUIScreenDriver) -> [UIBarButtonItem] {
        driver.navigationController?.topViewController?.navigationItem.trailingItemGroups
            .flatMap(\.barButtonItems) ?? []
    }
}
