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
    }

    @Test func searchIndexesNativeAudioPreferenceOnlyOnIOS() {
        let titles = GeneralSettingsView.settingsSearchEntries.map(\.title)
        #expect(
            titles.filter {
                $0 == L10n.SettingsDetails.General.PreferNativeAudioPlayer.title
            }.count == (Current.isCatalyst ? 0 : 1)
        )
        #expect(
            titles.filter {
                $0 == L10n.SettingsDetails.General.AllowHomeAssistantPlaybackControl.title
            }.count == (Current.isCatalyst ? 0 : 1)
        )
    }

    /// Every switch on the screen writes its setting (the screen redraws after each); with a
    /// browser that has private tabs picked, its private tab switch shows too.
    @Test func switchesWriteTheirSettings() async throws {
        let store = Current.settingsStore
        let keys = GeneralSettingsUserDefaultKey.self
        let saved = (
            restoreLastURL: store.restoreLastURL,
            preferNativeAudioPlayer: store.preferNativeAudioPlayer,
            allowHomeAssistantPlaybackControl: store.allowHomeAssistantPlaybackControl,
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
            store.preferNativeAudioPlayer = saved.preferNativeAudioPlayer
            store.allowHomeAssistantPlaybackControl = saved.allowHomeAssistantPlaybackControl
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
        store.preferNativeAudioPlayer = false
        store.allowHomeAssistantPlaybackControl = false
        prefs.set(OpenInBrowser.Firefox.rawValue, forKey: keys.openInBrowser.rawValue)
        prefs.set(false, forKey: keys.openInPrivateTab.rawValue)

        let driver = await SwiftUIScreenDriver.show(GeneralSettingsView())
        defer { driver.close() }

        let pinch = store.pinchToZoom
        let count = driver.views(of: UISwitch.self, in: driver.topView).count
        #expect(count >= 6)
        await driver.toggleSwitches()
        #expect(store.pinchToZoom != pinch)
        #expect(store.preferNativeAudioPlayer)
        #expect(store.allowHomeAssistantPlaybackControl)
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
