#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// Draws the LoRaWAN panel's pages and sheets on the fixture host, in light and dark. Recorded as
/// the other pages are: on an iPhone 17 simulator running iOS 27.2.
@Suite(.serialized, .sharedState)
@MainActor
struct LoRaWANSnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    private func assert(
        _ route: LoRaWANRoute,
        on host: DashboardPanelsPreviewHost? = nil,
        named name: String
    ) async {
        let host = host ?? DashboardIntegrationsPreviewFixtures.host()
        await assert(LoRaWANRouteView(route: route, host: host), on: host, named: name)
    }

    private func assert(_ view: some View, on host: DashboardPanelsPreviewHost, named name: String) async {
        await IntegrationsSnapshot.assert(
            NavigationStack {
                view
            }
            .integrationsDestination(host: host)
            .environmentObject(host.context),
            suite: "LoRaWANSnapshotTests",
            named: name
        )
    }

    private var emptyHost: DashboardPanelsPreviewHost {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.lorawan.network = ["connections": [], "devices": []]
        return host
    }

    private var refusingHost: DashboardPanelsPreviewHost {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.refusal = DashboardPanelError(message: "Unknown command.")
        return host
    }

    @Test func overview() async {
        await assert(.overview, named: "overview")
    }

    @Test func noConnections() async {
        await assert(.overview, on: emptyHost, named: "overview-no-connections")
        await assert(.connections, on: emptyHost, named: "connections-none")
        await assert(.topology, on: emptyHost, named: "topology-no-connections")
        await assert(.devices(connection: nil, isGroupedByConnection: false), on: emptyHost, named: "devices-none")
    }

    @Test func failed() async {
        await assert(.overview, on: refusingHost, named: "overview-failed")
        await assert(.topology, on: refusingHost, named: "topology-failed")
    }

    @Test func connections() async {
        await assert(.connections, named: "connections")
    }

    @Test func devices() async {
        await assert(.devices(connection: nil, isGroupedByConnection: false), named: "devices")
        await assert(.devices(connection: nil, isGroupedByConnection: true), named: "devices-grouped")
        await assert(.devices(connection: "01TTN", isGroupedByConnection: false), named: "devices-of-connection")
    }

    @Test func topology() async {
        await assert(.topology, named: "topology")
    }

    @Test func device() async throws {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let devices = LoRaWANNetwork(value: host.integrationsServer.lorawan.network).devices
        let gate = try #require(devices.first { $0.support == .integrationNotConfigured })
        await assert(
            LoRaWANDeviceView(host: host, model: LoRaWANPanelModel(), device: gate),
            on: host,
            named: "device"
        )
        let unknown = try #require(devices.first { $0.support == .missingIdentity })
        await assert(
            LoRaWANDeviceView(host: host, model: LoRaWANPanelModel(), device: unknown),
            on: host,
            named: "device-unidentified"
        )
    }

    @Test func addDevice() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let connections = LoRaWANNetwork(value: host.integrationsServer.lorawan.network).connections
        await assert(LoRaWANAddDeviceView(connections: connections), on: host, named: "add-device")
        for (connection, name) in zip(connections, ["add-device-console", "add-device-no-console"]) {
            await assert(LoRaWANAddDeviceConsoleView(connection: connection), on: host, named: name)
        }
    }
}
#endif
