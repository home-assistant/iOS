#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// Draws the Serial panel on the fixture host, in light and dark. Recorded as the other pages
/// are: on an iPhone 17 simulator running iOS 27.2.
@Suite(.serialized, .sharedState)
@MainActor
struct SerialSnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    private func assert(
        _ host: DashboardPanelsPreviewHost,
        named name: String,
        size: CGSize = PanelSnapshotRenderer.phone
    ) async {
        await IntegrationsSnapshot.assert(
            NavigationStack {
                SerialRouteView(route: .dashboard, host: host)
            }
            .integrationsDestination(host: host)
            .environmentObject(host.context),
            suite: "SerialSnapshotTests",
            named: name,
            size: size
        )
    }

    /// Ports in use, free and missing, with what uses them and who discovered them.
    @Test func ports() async {
        await assert(
            DashboardIntegrationsPreviewFixtures.host(),
            named: "ports",
            size: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1400)
        )
    }

    @Test func everyPortConnected() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let ports = host.integrationsServer.serial.ports.arrayValue ?? []
        host.integrationsServer.serial.ports = .array(Array(ports.prefix(2)))
        await assert(host, named: "all-connected")
    }

    @Test func noPorts() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.serial.ports = []
        await assert(host, named: "no-ports")
    }

    @Test func failed() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.refusal = DashboardPanelError(message: "Unknown command.")
        await assert(host, named: "failed")
    }

    @Test func portInformation() async throws {
        let port = try #require(SerialPort.list(from: DashboardSerialPreviewServer().ports).first)
        await IntegrationsSnapshot.assert(
            NavigationStack {
                SerialPortInfoView(port: port)
            },
            suite: "SerialSnapshotTests",
            named: "port-information"
        )
    }
}
#endif
