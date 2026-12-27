#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// Draws the pages of the Z-Wave panel on the fixture host, in light and dark. Recorded as the
/// other pages are: on an iPhone 17 simulator running iOS 27.2.
@Suite(.serialized, .sharedState)
@MainActor
struct ZWaveJSSnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    @Test(arguments: ZWaveJSSnapshotPage.allCases)
    func page(_ page: ZWaveJSSnapshotPage) async {
        await IntegrationsSnapshot.assert(
            page.view(),
            suite: "ZWaveJSSnapshotTests",
            named: page.rawValue,
            size: page.size
        )
    }

    @Test func theFixturesReadAsTheFrontendsTypes() throws {
        let server = DashboardZWaveJSPreviewServer()
        let network = try ZWaveJSNetwork(value: server.answer(.networkStatus(entryId: "e")).get())
        #expect(network.isConnected)
        #expect(network.controller.nodes.count == 5)
        #expect(network.offlineCount == 1)
        #expect(network.notReadyCount == 1)
        let entries = try ZWaveJSProvisioningEntry.list(from: server.answer(.provisioningEntries(entryId: "e")).get())
        #expect(ZWaveJSProvisioningEntry.waitingCount(in: entries) == 1)
        _ = server.answer(.unprovisionSmartStartNode(entryId: "e", dsk: entries[0].dsk, nodeId: nil))
        #expect(server.provisioningEntries.count == 2)
        _ = server.answer(.setLogLevel(entryId: "e", level: .debug))
        #expect(server.logLevel == "debug")
        let parameters = try ZWaveJSConfigParameter
            .byEndpoint(from: server.answer(.configParameters(deviceId: "d")).get())
        #expect(parameters.first?.parameters.map(\.property) == [1, 2, 3, 4, 9])
        #expect(parameters.first?.parameters.first?.control == .toggle)
    }
}
#endif
