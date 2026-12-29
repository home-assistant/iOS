#if os(iOS)
import HADashboardPanelsKit
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing

/// What the Zigbee pages say as a device joins, is configured again, or is looked for in vain.
@Suite(.sharedState)
@MainActor
struct ZHAPageActionsTests {
    private static func device(_ change: [String: HADashboardValue] = [:]) throws -> ZHADevice {
        let server = DashboardZHAPreviewServer()
        let value = try server.answer(.device(ieee: DashboardZHAPreviewFixtures.plugIEEE)).get()
        return try #require(ZHADevice(value: value.merging(change)))
    }

    @Test func aDeviceIsConfiguredAgainAndSaysHowItWent() async throws {
        let device = try Self.device()
        let page = IntegrationPageDriver { host in
            NavigationStack { ZHAReconfigureSheet(host: host, device: device) }
        }
        defer { page.screen.close() }
        await #expect(page.tap("Start reconfiguration"))
        await #expect(page.says("Device reconfiguration complete."))
        await #expect(page.tap("Show details"))
        await #expect(page.says("OnOff"))
        await #expect(page.says("Binding"))
        await #expect(page.tap("Hide details"))
        await #expect(page.says("Show details"))
    }

    @Test(arguments: [
        ("PAIRED", "Device found", "Starting interview"),
        ("INTERVIEW_COMPLETE", "Interview complete", "Configuring"),
        ("CONFIGURED", "Configuration complete", "Initializing"),
        ("INITIALIZED", "Initialization complete", "The device is ready to use"),
    ])
    func aDeviceThatJoinsSaysHowFarItIs(status: String, title: String, text: String) async throws {
        let device = try Self.device(["pairing_status": .string(status)])
        let page = IntegrationPageDriver { _ in ZHAPairingStatusCard(device: device) }
        defer { page.screen.close() }
        await #expect(page.says(title))
        await #expect(page.says(text))
    }

    @Test(arguments: [
        (1800, "30 minutes"), (3600, "1 hour"), (7200, "2 hours (default)"), (21600, "6 hours"),
        (43200, "12 hours"), (86400, "24 hours"), (100, "Custom"),
    ])
    func theTimeADeviceIsUnavailableAfterIsWrittenOut(seconds: Double, text: String) async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        _ = await host.integrations(.zha(.updateConfiguration([
            "zha_options": ["consider_unavailable_mains": .number(seconds)],
        ])))
        let page = IntegrationPageDriver(host: host) { host in
            NavigationStack { ZHAOptionsPage(host: host) }
        }
        defer { page.screen.close() }
        await #expect(page.says(text))
    }

    /// The server is asked for them: they are not among the words every page has.
    @Test func theSettingsAreCalledWhatTheServerCallsThem() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let panel = IntegrationPageDriver(host: host) { host in NavigationStack { ZHADashboardPage(host: host) } }
        await #expect(panel.says("Alarm control panel options"))
        panel.screen.close()
        #expect(host.flowRequests == [.translations(category: .configPanel, integrations: ["zha"])])

        host.flowWords = ["component.zha.config_panel.zha_alarm_options.alarm_master_code": "Secret code"]
        let section = IntegrationPageDriver(host: host) { host in
            NavigationStack { ZHAConfigSectionPage(host: host, sectionId: "zha_alarm_options") }
        }
        await #expect(section.says("Secret code"))
        // What the server has no word for goes by its own name.
        await #expect(section.says("alarm_failed_tries"))
        section.screen.close()
    }

    @Test func whatIsNotThereIsSaid() async {
        let group = IntegrationPageDriver { host in NavigationStack { ZHAGroupPage(host: host, groupId: 99) } }
        await #expect(group.says(FrontendStrings.uiPanelConfigZhaGroupsGroupNotFound))
        group.screen.close()
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.configEntries = []
        let panel = IntegrationPageDriver(host: host) { host in NavigationStack { ZHADashboardPage(host: host) } }
        await #expect(panel.says(FrontendStrings.uiPanelConfigZhaDevicePageNotFound))
        panel.screen.close()
    }
}
#endif
