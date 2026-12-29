#if os(iOS)
import HADashboardPanelsKit
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing

/// A page that could not read what it shows says why, instead of turning for ever.
@Suite(.sharedState)
@MainActor
struct IntegrationPagesRefusalTests {
    private func says(
        _ text: String,
        @ViewBuilder _ page: (DashboardPanelsPreviewHost) -> some View
    ) async -> Bool {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.refusal = DashboardPanelError(message: "Not allowed")
        let driver = IntegrationPageDriver(host: host) { host in NavigationStack { page(host) } }
        defer { driver.screen.close() }
        return await driver.says(text)
    }

    @Test func theZigbeePages() async throws {
        let value = try DashboardZHAPreviewServer().answer(.device(ieee: DashboardZHAPreviewFixtures.plugIEEE)).get()
        let device = try #require(ZHADevice(value: value))
        await #expect(says(FrontendStrings.uiPanelConfigZhaNetworkHealthLoadingError) { ZHANetworkHealthPage(host: $0)
        })
        await #expect(says(FrontendStrings.uiPanelConfigZhaGroupsLoadFailed) { ZHAGroupsPage(host: $0) })
        await #expect(says(FrontendStrings.uiPanelConfigZhaDevicePageBindingsError) { ZHADeviceBindingsView(
            host: $0,
            device: device
        ) })
        await #expect(says(FrontendStrings.uiPanelConfigZhaClustersLoadFailed) { ZHAManageClustersView(
            host: $0,
            device: device
        ) })
    }

    @Test func theOthers() async {
        await #expect(says("Not allowed") { ThreadDashboardPage(host: $0) })
        await #expect(says("Not allowed") { MQTTDeviceDebugInfoSheet(host: $0, deviceId: "mqtt-1") })
    }
}
#endif
