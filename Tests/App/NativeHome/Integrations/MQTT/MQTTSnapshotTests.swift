#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// Draws the pages of the MQTT panel on the fixture host, in light and dark. Recorded as the
/// other pages are: on an iPhone 17 simulator running iOS 27.2.
@Suite(.serialized, .sharedState)
@MainActor
struct MQTTSnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    private func view(_ page: some View, host: DashboardPanelsPreviewHost) -> some View {
        NavigationStack {
            page
        }
        .integrationsDestination(host: host)
        .environmentObject(host.context)
    }

    @Test func panel() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            view(MQTTConfigPage(host: host), host: host),
            suite: "MQTTSnapshotTests",
            named: "panel",
            size: CGSize(width: 402, height: 1700)
        )
    }

    @Test func panelWithoutAnEntry() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.configEntries = []
        await IntegrationsSnapshot.assert(
            view(MQTTConfigPage(host: host), host: host),
            suite: "MQTTSnapshotTests",
            named: "panel-not-configured"
        )
    }

    @Test func deviceDebugInfo() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            view(MQTTDeviceDebugInfoSheet(host: host, deviceId: "mqtt-1"), host: host),
            suite: "MQTTSnapshotTests",
            named: "device-debug-info",
            size: CGSize(width: 402, height: 1400)
        )
    }

    @Test func theServerKeepsWhatWasPublished() throws {
        let server = DashboardMQTTPreviewServer()
        _ = server.answer(.publish(topic: "a/b", payload: "1", qos: 2, retain: true))
        #expect(server.published == [MQTTMessage(topic: "a/b", payload: "1", qos: 2, retain: true)])
        let info = try MQTTDeviceDebugInfo(value: server.answer(.deviceDebugInfo(deviceId: "d")).get())
        #expect(info.entities.first?.subscriptions.first?.messages.count == 2)
        #expect(info.triggers.count == 1)
    }
}
#endif
