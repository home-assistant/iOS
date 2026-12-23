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

    /// A page opened from the More list covers the tabs, so it has a spinner of its own.
    @available(iOS 27.0, *)
    @Test func thePageOverTheMoreListHasTheSpinnerToo() async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub(installsAPI: true)
        let suiteName = "NativeHomeConnectingItemTests.more"
        let userDefaults = try #require(UserDefaults(suiteName: suiteName))
        defer { userDefaults.removePersistentDomain(forName: suiteName) }
        let overlayState = WebFrontendOverlayState()
        overlayState.currentPath = "/home"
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

    /// Assist's symbol is one of the app's own: without it the bar would have a button with nothing
    /// in it.
    @Test func assistsSymbolIsInTheAppsCatalogue() {
        #expect(UIImage(named: NativeHomeBarAction.assistSymbolName)?.isSymbolImage == true)
    }

    // MARK: - Helpers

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
