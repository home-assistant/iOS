#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// Draws the Modbus panel on the fixture host, in light and dark. Recorded as the other pages
/// are: on an iPhone 17 simulator running iOS 27.0.
@Suite(.serialized, .sharedState)
@MainActor
struct ModbusSnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    private func assert(_ host: DashboardPanelsPreviewHost, named name: String) async {
        await IntegrationsSnapshot.assert(
            NavigationStack {
                ModbusDashboardPage(host: host)
            }
            .integrationsDestination(host: host)
            .environmentObject(host.context),
            suite: "ModbusSnapshotTests",
            named: name
        )
    }

    @Test func connections() async {
        await assert(DashboardIntegrationsPreviewFixtures.host(), named: "connections")
    }

    @Test func noConnections() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.modbus.connections = ["connections": []]
        await assert(host, named: "no-connections")
    }

    @Test func failed() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.refusal = DashboardPanelError(message: "Unknown command.")
        await assert(host, named: "failed")
    }
}
#endif
