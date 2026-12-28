import Foundation
import HADashboardPanelsKit

/// What the preview host answers the Thread panel with: two networks' credentials, three border
/// routers found on the network, and one Open Thread Border Router. What the pages change (the
/// preferred network, deleted and added credentials, the channel) is kept; nothing is sent
/// anywhere.
@MainActor
final class DashboardThreadPreviewServer {
    private(set) var datasets = DashboardThreadPreviewFixtures.datasets
    private(set) var otbrInfo = DashboardThreadPreviewFixtures.otbrInfo
    /// What the discovery of border routers sends, oldest first; it then stays open.
    var routerMessages = DashboardThreadPreviewFixtures.routerMessages

    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: ThreadServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .listDatasets:
            return .success(["datasets": .array(datasets)])
        case .datasetTLV:
            return .success(["tlv": "0e080000000000010000000300000f35060004001fffe0"])
        case let .addDatasetTLV(source, _):
            datasets.append([
                "dataset_id": .string("01THREADNEW\(datasets.count)"), "extended_pan_id": "0011223344556677",
                "network_name": "Added", "channel": 20, "pan_id": "cafe", "preferred": false, "source": .string(source),
            ])
            return .success(.null)
        case let .deleteDataset(datasetId):
            datasets.removeAll { $0["dataset_id"]?.stringValue == datasetId }
            return .success(.null)
        case let .setPreferredDataset(datasetId):
            datasets = datasets.map { $0.merging(["preferred": .bool($0["dataset_id"]?.stringValue == datasetId)]) }
            return .success(.null)
        case .setPreferredBorderAgent, .otbrCreateNetwork, .otbrSetNetwork:
            return .success(.null)
        case .otbrInfo:
            return .success(otbrInfo)
        case .otbrSetChannel:
            return .success(["delay": 300])
        }
    }

    /// What the server sends to a subscription.
    func events(_ subscription: ThreadServerSubscription) -> AsyncStream<HADashboardValue> {
        let messages = routerMessages
        return AsyncStream { continuation in
            for message in messages {
                continuation.yield(message)
            }
        }
    }
}
