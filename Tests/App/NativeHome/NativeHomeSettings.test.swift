import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

/// Home Assistant's settings as the app lists them among its own.
struct NativeHomeSettingsTests {
    @Test func everyPageOfHomeAssistantsHasItsOwnName() {
        for page in ConfigDashboardPage.allCases {
            #expect(!page.title.isEmpty)
            #expect(!page.summary.isEmpty)
        }
        #expect(Set(ConfigDashboardPage.allCases.map(\.title)).count == ConfigDashboardPage.allCases.count)
        #expect(ConfigDashboardPage.devices.title == FrontendStrings.uiPanelConfigDashboardDevicesMain)
        #expect(
            ConfigDashboardPage.voiceAssistants.summary == FrontendStrings
                .uiPanelConfigDashboardVoiceAssistantsSecondary
        )
    }

    @Test func aPageIsFoundByItsNameOrByWhatItIsAbout() {
        #expect(ConfigDashboardPage.devices.matches(searchQuery: "devices"))
        // System is where backups are.
        #expect(ConfigDashboardPage.system.matches(searchQuery: "backups"))
        #expect(!ConfigDashboardPage.system.matches(searchQuery: "zigbee"))
        #expect(ConfigDashboardPage.tools.matches(searchQuery: "  "))
    }
}
