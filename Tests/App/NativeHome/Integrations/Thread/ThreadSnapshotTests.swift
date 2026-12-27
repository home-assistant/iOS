#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// Draws the pages of the Thread panel on the fixture host, in light and dark. Recorded as the
/// other pages are: on an iPhone 17 simulator running iOS 27.0.
@Suite(.serialized, .sharedState)
@MainActor
struct ThreadSnapshotTests {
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

    @Test func dashboard() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            view(ThreadDashboardPage(host: host), host: host),
            suite: "ThreadSnapshotTests",
            named: "dashboard",
            size: CGSize(width: 402, height: 1500),
            // The border routers come over a subscription, after the networks.
            settle: 1
        )
    }

    @Test func dashboardWithoutAPreferredNetwork() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        _ = await host.integrations(.thread(.deleteDataset(datasetId: "01THREADHOME")))
        await IntegrationsSnapshot.assert(
            view(ThreadDashboardPage(host: host), host: host),
            suite: "ThreadSnapshotTests",
            named: "dashboard-no-preferred",
            size: CGSize(width: 402, height: 1500),
            settle: 1
        )
    }

    @Test func networkInfo() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            view(ThreadNetworkInfoPage(host: host, datasetId: "01THREADHOME"), host: host),
            suite: "ThreadSnapshotTests",
            named: "network-info"
        )
    }

    @Test func networkInfoOfANetworkThatIsNotThere() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            view(ThreadNetworkInfoPage(host: host, datasetId: "made-up"), host: host),
            suite: "ThreadSnapshotTests",
            named: "network-info-not-found"
        )
    }

    @Test func theFixturesReadAsTheFrontendsTypes() throws {
        let server = DashboardThreadPreviewServer()
        let datasets = try ThreadDataset.list(from: server.answer(.listDatasets).get())
        #expect(datasets.map(\.isPreferred) == [true, false])
        var discovery = ThreadRouterDiscovery()
        for message in DashboardThreadPreviewFixtures.routerMessages {
            discovery.process(message)
        }
        let networks = ThreadNetwork.group(routers: discovery.routers, datasets: datasets)
        #expect(networks.preferred?.routers.count == 2)
        #expect(networks.others.map(\.name) == ["NEST-PAN-1234", "OldNetwork"])
        #expect(networks.others.map(\.canDeleteDataset) == [false, true])
        let otbr = try OTBRInfo.dictionary(from: server.answer(.otbrInfo).get())
        #expect(datasets.first.flatMap { OTBRInfo.find(in: otbr, for: $0) }?.channel == 15)
        _ = server.answer(.setPreferredDataset(datasetId: "01THREADOLD"))
        let afterwards = try ThreadDataset.list(from: server.answer(.listDatasets).get())
        #expect(afterwards.map(\.isPreferred) == [false, true])
        _ = server.answer(.deleteDataset(datasetId: "01THREADHOME"))
        #expect(server.datasets.count == 1)
        let answer = try server.answer(.otbrSetChannel(extendedAddress: "a", channel: 20)).get()
        #expect(OTBRInfo.channelChangeMinutes(from: answer) == 5)
    }
}
#endif
