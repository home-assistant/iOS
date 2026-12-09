import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// `.sharedState` rather than an isolated environment: the switch stores its value from SwiftUI's
/// own update pass, which reads the global `Current`. Its settings store is a private suite.
@MainActor
@Suite(.sharedState)
struct GreetingsSettingsViewTests {
    @Test func rendersTheFlightGreetingSetting() {
        let settings = PrivateSettingsStore()
        defer { settings.restore() }
        Current.settingsStore.flightGreetingsEnabled = true

        assertLightDarkSnapshots(of: NavigationView { GreetingsSettingsView() }, drawHierarchyInKeyWindow: true)
    }

    @Test func flippingTheSwitchStoresTheSetting() async {
        let settings = PrivateSettingsStore()
        defer { settings.restore() }
        Current.settingsStore.flightGreetingsEnabled = true

        let driver = await SwiftUIScreenDriver.show(GreetingsSettingsView())
        defer { driver.close() }
        #expect(driver.views(of: UISwitch.self).map(\.isOn) == [true])

        await driver.toggleSwitches()
        #expect(Current.settingsStore.flightGreetingsEnabled == false)
        await driver.toggleSwitches()
        #expect(Current.settingsStore.flightGreetingsEnabled == true)
    }
}
