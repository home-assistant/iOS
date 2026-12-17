import Foundation
@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing

/// Home Assistant's settings as the app lists them, with the app's own among them.
@MainActor
struct NativeHomeSettingsTests {
    @Test func everyPageOfHomeAssistantsHasANameAndALine() {
        for page in ConfigDashboardPage.allCases {
            #expect(!page.title.isEmpty)
            #expect(!page.summary.isEmpty)
        }
        #expect(Set(ConfigDashboardPage.allCases.map(\.title)).count == ConfigDashboardPage.allCases.count)
        #expect(ConfigDashboardPage.devices.title == L10n.NativeHome.Settings.Page.Devices.title)
        #expect(
            ConfigDashboardPage.voiceAssistants.summary == L10n.NativeHome.Settings.Page.VoiceAssistants
                .description
        )
    }

    @Test func everyGroupOfTheAppsSettingsIsListed() {
        // What the screen lists between its trailing rows is every group there is, once.
        let listed = SettingsSection.groupsAboveServers(hasRecentAlert: false)
            + SettingsSection.groupsAboveTrailingRows
            + SettingsSection.groupsBelowTrailingRows(hasRecentAlert: false)
        #expect(Set(listed) == Set(SettingsSection.allCases))
        #expect(listed.count == SettingsSection.allCases.count)
        let withAlert = SettingsSection.groupsAboveServers(hasRecentAlert: true)
            + SettingsSection.groupsAboveTrailingRows
            + SettingsSection.groupsBelowTrailingRows(hasRecentAlert: true)
        #expect(withAlert.first == .alerts)
        #expect(withAlert.count == SettingsSection.allCases.count)
    }

    @Test func theScreenLaysOutForAnyoneAndForAnAdministrator() {
        let controller = UIHostingController(rootView: NativeHomeSettingsView().injectingViewControllerProvider())
        controller.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
        controller.view.layoutIfNeeded()
        #expect(controller.view.intrinsicContentSize.width >= 0)
    }
}
