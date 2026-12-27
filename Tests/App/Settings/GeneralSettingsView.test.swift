@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

@Suite(.sharedState)
@MainActor
struct GeneralSettingsViewTests {
    /// Building the screen is what constructs the Enhanced Security row, which is the only place
    /// that setting is reachable from.
    @Test func buildsTheEnhancedWebSecurityRow() {
        _ = GeneralSettingsView().body
    }

    /// "Remember last page" lives here again, so search has to lead here for it, except on Catalyst,
    /// where the toggle is not shown.
    @Test func searchIndexesRememberLastPageWhereTheToggleShows() {
        let titles = GeneralSettingsView.settingsSearchEntries.map(\.title)
        #expect(titles.contains(L10n.SettingsDetails.General.Restoration.title) == !Current.isCatalyst)
        #expect(titles.contains(L10n.DashboardPreview.title) == !Current.isCatalyst)
    }

    @Test func dashboardSwitchEnablesAndDisablesSavedPreviews() async throws {
        let store = Current.settingsStore
        let key = "offlineDashboardPreviewEnabled"
        let previous = store.prefs.object(forKey: key)
        let servers = Current.servers
        defer {
            Current.servers = servers
            store.prefs.set(previous, forKey: key)
        }
        // Without HTTP servers there is no Enhanced Security section after the page settings.
        Current.servers = FakeServerManager()
        store.prefs.removeObject(forKey: key)
        #expect(!store.dashboardPreviewEnabled)
        let otherWindow = await SwiftUIScreenDriver.show(GeneralSettingsView())
        defer { otherWindow.close() }
        let otherRow = try #require(otherWindow.rows.last)
        for enabled in [true, false] {
            // Reopen the screen and reach the switch by scrolling, as on a phone.
            let driver = await SwiftUIScreenDriver.show(GeneralSettingsView(), size: CGSize(width: 390, height: 540))
            defer { driver.close() }
            let list = try #require(driver.list)
            let row = try #require(driver.rows.last)
            list.scrollToItem(at: row, at: .centeredVertically, animated: false)
            await driver.settle()
            let offset = list.contentOffset.y
            let cell = try #require(list.cellForItem(at: row))
            let toggle = try #require(driver.views(of: UISwitch.self, in: cell).first)
            #expect(toggle.isOn == !enabled)
            toggle.setOn(enabled, animated: false)
            toggle.sendActions(for: .valueChanged)
            await driver.settle()
            #expect(store.dashboardPreviewEnabled == enabled)
            #expect(driver.list === list)
            #expect(abs(list.contentOffset.y - offset) < 1)
            #expect(list.indexPathsForVisibleItems.contains(row))
            await otherWindow.settle()
            let otherCell = try #require(otherWindow.list?.cellForItem(at: otherRow))
            #expect(otherWindow.views(of: UISwitch.self, in: otherCell).first?.isOn == enabled)
        }
    }

    /// Every switch on the screen writes its setting (the screen redraws after each); with a
    /// browser that has private tabs picked, its private tab switch shows too.
    @Test func switchesWriteTheirSettings() async throws {
        let store = Current.settingsStore
        let keys = GeneralSettingsUserDefaultKey.self
        let previousDashboard = store.prefs.object(forKey: "offlineDashboardPreviewEnabled")
        defer { store.prefs.set(previousDashboard, forKey: "offlineDashboardPreviewEnabled") }
        let saved = (
            restoreLastURL: store.restoreLastURL,
            pinchToZoom: store.pinchToZoom,
            fullScreen: store.fullScreen,
            refresh: store.refreshWebViewAfterInactive,
            enhanced: store.enhancedWebSecurityEnabled,
            browser: prefs.object(forKey: keys.openInBrowser.rawValue),
            privateTab: prefs.object(forKey: keys.openInPrivateTab.rawValue),
            confirm: prefs.object(forKey: keys.confirmBeforeOpeningUrl.rawValue)
        )
        let previousCatalyst = Current.isCatalyst
        defer {
            store.restoreLastURL = saved.restoreLastURL
            store.pinchToZoom = saved.pinchToZoom
            store.fullScreen = saved.fullScreen
            store.refreshWebViewAfterInactive = saved.refresh
            store.enhancedWebSecurityEnabled = saved.enhanced
            prefs.set(saved.browser, forKey: keys.openInBrowser.rawValue)
            prefs.set(saved.privateTab, forKey: keys.openInPrivateTab.rawValue)
            prefs.set(saved.confirm, forKey: keys.confirmBeforeOpeningUrl.rawValue)
            Current.isCatalyst = previousCatalyst
        }
        Current.isCatalyst = false
        prefs.set(OpenInBrowser.Firefox.rawValue, forKey: keys.openInBrowser.rawValue)
        prefs.set(false, forKey: keys.openInPrivateTab.rawValue)

        // A switch redraws the entire list. Take the rows from one stable layout
        // and reopen it for each change, as for the pickers below.
        let preview = store.dashboardPreviewEnabled
        let initial = await SwiftUIScreenDriver.show(GeneralSettingsView())
        let rows = initial.rows.filter { row in
            guard let cell = initial.list?.cellForItem(at: row) else { return false }
            return !initial.views(of: UISwitch.self, in: cell).isEmpty
        }
        initial.close()
        #expect(rows.count >= 7)
        for row in rows {
            let driver = await SwiftUIScreenDriver.show(GeneralSettingsView())
            defer { driver.close() }
            let cell = try #require(driver.list?.cellForItem(at: row))
            let toggle = try #require(driver.views(of: UISwitch.self, in: cell).first)
            toggle.setOn(!toggle.isOn, animated: false)
            toggle.sendActions(for: .valueChanged)
            await driver.settle()
        }
        #expect(store.pinchToZoom != saved.pinchToZoom)
        #expect(store.restoreLastURL != saved.restoreLastURL)
        #expect(store.fullScreen != saved.fullScreen)
        #expect(store.refreshWebViewAfterInactive != saved.refresh)
        #expect(store.dashboardPreviewEnabled != preview)
        #expect(prefs.bool(forKey: keys.openInPrivateTab.rawValue))
    }

    /// The browser and page zoom pickers store the choice made in their menus.
    @Test func pickersStoreTheChoice() async throws {
        let store = Current.settingsStore
        let browserKey = GeneralSettingsUserDefaultKey.openInBrowser.rawValue
        let savedBrowser = prefs.object(forKey: browserKey)
        let savedZoom = store.pageZoom
        let previousCatalyst = Current.isCatalyst
        defer {
            prefs.set(savedBrowser, forKey: browserKey)
            store.pageZoom = savedZoom
            Current.isCatalyst = previousCatalyst
        }
        Current.isCatalyst = false
        prefs.set(OpenInBrowser.SafariInApp.rawValue, forKey: browserKey)
        let zoom = try #require(SettingsStore.PageZoom.allCases.first { $0 != savedZoom })

        // Each choice redraws the whole screen, so every pick gets a freshly shown screen.
        @MainActor func choose(_ title: String) async throws {
            let driver = await SwiftUIScreenDriver.show(GeneralSettingsView())
            defer { driver.close() }
            for button in driver.menuButtonsInViewOrder {
                if await driver.menuItemTitles(of: button).contains(title) {
                    try await #require(driver.chooseMenuItem(title, in: button))
                    return
                }
            }
            Issue.record("No menu offers \(title)")
        }
        try await choose(OpenInBrowser.Safari.title)
        #expect(prefs.string(forKey: browserKey) == OpenInBrowser.Safari.rawValue)
        try await choose(zoom.description)
        #expect(store.pageZoom == zoom)
    }
}
