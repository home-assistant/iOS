#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// The connectivity list, on a server with every protocol and on one with none.
@Suite(.serialized, .sharedState)
@MainActor
struct ConnectivitySnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    @Test func everyProtocol() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            NavigationStack { DashboardConnectivityPage(host: host) }.environmentObject(host.context),
            suite: "ConnectivitySnapshotTests",
            named: "every-protocol"
        )
    }

    @Test func noProtocol() async {
        let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        await IntegrationsSnapshot.assert(
            NavigationStack { DashboardConnectivityPage(host: host) }.environmentObject(host.context),
            suite: "ConnectivitySnapshotTests",
            named: "no-protocol"
        )
    }
}
#endif
