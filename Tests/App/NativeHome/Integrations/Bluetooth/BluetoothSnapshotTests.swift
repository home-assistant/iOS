#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// The Bluetooth panel's pages on the fixture host.
@Suite(.serialized, .sharedState)
@MainActor
struct BluetoothSnapshotTests {
    private static let suite = "BluetoothSnapshotTests"

    init() {
        IntegrationsSnapshot.setUp()
    }

    private func assert(_ route: BluetoothRoute, named name: String, on host: DashboardPanelsPreviewHost) async {
        await IntegrationsSnapshot.assert(
            NavigationStack { BluetoothRouteView(route: route, host: host) }.environmentObject(host.context),
            suite: Self.suite,
            named: name,
            // What the scanners hear comes in after the page has loaded.
            settle: 1
        )
    }

    @Test func dashboard() async {
        await assert(.dashboard, named: "dashboard", on: DashboardIntegrationsPreviewFixtures.host())
    }

    @Test func dashboardWithAScannerInTheWrongMode() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.bluetooth.hasModeMismatch = true
        await assert(.dashboard, named: "dashboard-warning", on: host)
    }

    @Test func dashboardWithoutAdapters() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.bluetooth.hasAdapters = false
        await assert(.dashboard, named: "dashboard-offline", on: host)
    }

    @Test func dashboardThatCouldNotBeRead() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.refusal = DashboardPanelError(message: "Unauthorized")
        await assert(.dashboard, named: "dashboard-failed", on: host)
    }

    @Test func adapters() async {
        await assert(.adapterInfo, named: "adapters", on: DashboardIntegrationsPreviewFixtures.host())
    }

    @Test func adaptersWithAScannerInTheWrongMode() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.bluetooth.hasModeMismatch = true
        await assert(.adapterInfo, named: "adapters-warning", on: host)
    }

    @Test func adaptersWithNone() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.bluetooth.hasAdapters = false
        await assert(.adapterInfo, named: "adapters-none", on: host)
    }

    @Test func advertisementMonitor() async {
        await assert(
            .advertisementMonitor(address: nil),
            named: "advertisements",
            on: DashboardIntegrationsPreviewFixtures.host()
        )
    }

    @Test func advertisementMonitorWithNothingHeard() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.bluetooth.hasAdapters = false
        await assert(.advertisementMonitor(address: nil), named: "advertisements-none", on: host)
    }

    @Test func advertisementData() async throws {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let advertisement = try #require(
            DashboardBluetoothPreviewServer.advertisements.arrayValue?.first
                .flatMap(BluetoothAdvertisement.init(value:))
        )
        await IntegrationsSnapshot.assert(
            NavigationStack {
                BluetoothDeviceInfoView(host: host, advertisement: advertisement, deviceId: "thermometer")
            }
            .environmentObject(host.context),
            suite: Self.suite,
            named: "advertisement-data"
        )
    }

    @Test func connectionMonitor() async {
        await assert(
            .connectionMonitor(source: nil),
            named: "connections",
            on: DashboardIntegrationsPreviewFixtures.host()
        )
    }

    @Test func connectionMonitorWithNoConnections() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.bluetooth.hasAdapters = false
        await assert(.connectionMonitor(source: nil), named: "connections-none", on: host)
    }

    @Test func visualization() async {
        await assert(.visualization, named: "visualization", on: DashboardIntegrationsPreviewFixtures.host())
    }
}
#endif
