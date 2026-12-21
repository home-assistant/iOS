import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// A screen of the settings asked for from elsewhere (the native home's search) is shown as soon
/// as the settings are on screen.
@MainActor
@Suite(.sharedState)
struct SettingsViewRequestedScreenTests {
    @Test func aRequestedScreenIsPushed() async {
        Current.servers = FakeServerManager(initial: 1)
        let presenter = AppSettingsPresenter()
        let driver = await SwiftUIScreenDriver.show(
            SettingsView(recentAlerts: RecentServerAlertsObserver(fetch: { [] }))
                .environment(\.appSettingsPresenter, presenter)
                .injectingViewControllerProvider(),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }
        let root = driver.depth

        presenter.requestedItem = .servers

        let pushed = await driver.waitUntil { driver.depth > root }
        #expect(pushed)
        // Shown, the request is gone: left behind, it opened the settings on that screen every
        // time after.
        let cleared = await driver.waitUntil { presenter.requestedItem == nil }
        #expect(cleared)
    }
}
