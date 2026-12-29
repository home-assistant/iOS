#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// Draws the pages and device dialogs of the Matter panel on the fixture host, in light and dark.
/// Recorded as the other pages are: on an iPhone 17 simulator running iOS 27.2.
@Suite(.serialized, .sharedState)
@MainActor
struct MatterSnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    @Test(arguments: MatterSnapshotPage.allCases)
    func page(_ page: MatterSnapshotPage) async {
        await IntegrationsSnapshot.assert(page.view(), suite: "MatterSnapshotTests", named: page.rawValue)
    }

    /// The step after a device was added: a sensor, whose type can be set.
    @Test func deviceAdded() async {
        let host = MatterAddDeviceHost()
        host.entries = ["binary_sensor.door": ["entity_id": "binary_sensor.door", "original_device_class": "door"]]
        host.setUp = {
            host.devices.append(MatterAddDeviceHost.device("new", node: "deviceid_2", name: "Door sensor"))
            host.entities.append(MatterAddDeviceHost.entity("binary_sensor.door", device: "new"))
            return .success("Front door")
        }
        let model = MatterAddDeviceModel(host: host)
        await model.addNew()
        await IntegrationsSnapshot.assert(
            NavigationStack { MatterAddDeviceSheet(host: host, model: model) }.environmentObject(host.context),
            suite: "MatterSnapshotTests",
            named: "device-added"
        )
    }

    @Test func theFixturesReadAsTheFrontendsTypes() throws {
        let server = DashboardMatterPreviewServer()
        let topology = try MatterNetworkTopology(value: server.answer(.networkTopology(refresh: false)).get())
        #expect(topology.nodes.map(\.category) == [
            .borderRouter,
            .wifiAccessPoint,
            .router,
            .endDevice,
            .offline,
            .bridge,
        ])
        let diagnostics = try MatterNodeDiagnostics(value: server.answer(.nodeDiagnostics(deviceId: "d")).get())
        #expect(diagnostics.activeFabrics.map(\.name) == ["Nabu Casa", "Apple Home", "Google"])
        #expect(!diagnostics.canRemove(diagnostics.activeFabrics[0]))
        #expect(diagnostics.canRemove(diagnostics.activeFabrics[1]))
        _ = server.answer(.removeFabric(deviceId: "d", fabricIndex: 2))
        let afterwards = try MatterNodeDiagnostics(value: server.answer(.nodeDiagnostics(deviceId: "d")).get())
        #expect(afterwards.activeFabrics.count == 2)
        let ping = try MatterPingResult(value: server.answer(.pingNode(deviceId: "d")).get())
        #expect(ping.entries.map(\.isReachable) == [true, false])
        let window = try MatterCommissioningParameters(
            value: server.answer(.openCommissioningWindow(deviceId: "d"))
                .get()
        )
        #expect(window?.formattedManualCode == "3497-011-2332")
        server.failure = DashboardPanelError(message: "No")
        #expect(server.answer(.interviewNode(deviceId: "d")) == .failure(DashboardPanelError(message: "No")))
    }
}
#endif
