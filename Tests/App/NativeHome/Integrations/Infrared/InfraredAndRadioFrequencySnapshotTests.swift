#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// Draws the pages of the infrared and radio frequency panels on the fixture host, in light and
/// dark. Recorded as the other pages are: on an iPhone 17 simulator running iOS 27.2.
@Suite(.serialized, .sharedState)
@MainActor
struct InfraredAndRadioFrequencySnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    private func assert(_ route: IntegrationsRoute, named name: String) async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            NavigationStack {
                IntegrationsRouteView(route: route, host: host)
            }
            .integrationsDestination(host: host)
            .environmentObject(host.context),
            suite: "InfraredAndRadioFrequencySnapshotTests",
            named: name
        )
    }

    @Test func infraredDashboard() async {
        await assert(.infrared(.dashboard), named: "infrared-dashboard")
    }

    @Test func infraredDevices() async {
        await assert(.infrared(.devices), named: "infrared-devices")
    }

    @Test func radioFrequencyDashboard() async {
        await assert(.radioFrequency(.dashboard), named: "radio-frequency-dashboard")
    }

    @Test func radioFrequencyDevices() async {
        await assert(.radioFrequency(.devices), named: "radio-frequency-devices")
    }

    @Test func theInfraredDevicesAreReadFromTheHome() {
        let devices = InfraredDevice.devices(in: DashboardIntegrationsPreviewFixtures.context)
        #expect(devices.map(\.name) == ["Bedroom blaster", "Living room IR proxy"])
        #expect(devices.map(\.type) == [.emitter, .both])
        #expect(devices.map(\.isOnline) == [false, true])
    }
}
#endif
