import HADashboardPanelsKit
import Shared
import SwiftUI

/// A Thread network's information (`thread-network-info-page`): its name, channel, ids, and where
/// this server runs a border router on it, that router's address and its active dataset.
struct ThreadNetworkInfoPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    private let datasetId: String
    @State private var state = DashboardSystemLoadState<ThreadDataset?>.loading
    @State private var otbr: OTBRInfo?

    init(host: Host, datasetId: String) {
        self.host = host
        self.datasetId = datasetId
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(dataset):
                if let dataset {
                    IntegrationPageScroll {
                        HAGroupedList {
                            HAListItemValue(
                                label: FrontendStrings.uiPanelConfigThreadNetworkInfoNetworkName,
                                value: dataset.networkName ?? ""
                            )
                            HAListItemValue(
                                label: FrontendStrings.uiPanelConfigThreadNetworkInfoChannel,
                                value: dataset.channel.map(String.init) ?? ""
                            )
                            HAListItemValue(
                                label: FrontendStrings.uiPanelConfigThreadNetworkInfoPanId,
                                value: dataset.panId ?? ""
                            )
                            HAListItemValue(
                                label: FrontendStrings.uiPanelConfigThreadNetworkInfoExtendedPanId,
                                value: dataset.extendedPanId
                            )
                            HAListItemValue(
                                label: FrontendStrings.uiPanelConfigThreadNetworkInfoDatasetId,
                                value: dataset.datasetId
                            )
                            if let otbr {
                                HAListItemValue(
                                    label: FrontendStrings.uiPanelConfigThreadNetworkInfoOtbrUrl,
                                    value: otbr.url ?? ""
                                )
                            }
                        }
                        if let tlvs = otbr?.activeDatasetTLVs {
                            IntegrationSectionHeader(FrontendStrings.uiPanelConfigThreadNetworkInfoActiveDatasetTlvs)
                            HACodeText(tlvs)
                        }
                    }
                } else {
                    HAEmptyStateView(
                        icon: .alertCircleOutlineIcon,
                        description: FrontendStrings.uiPanelConfigThreadNetworkInfoNotFound
                    ) {}
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigThreadNetworkInfoTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            switch await host.integrations(.thread(.listDatasets)) {
            case let .success(value):
                let dataset = ThreadDataset.list(from: value).first { $0.datasetId == datasetId }
                state = .loaded(dataset)
                if let dataset, host.context.hass.components.contains("otbr"),
                   case let .success(info) = await host.integrations(.thread(.otbrInfo)) {
                    otbr = OTBRInfo.find(in: OTBRInfo.dictionary(from: info), for: dataset)
                }
            case let .failure(failure):
                state = .failed(failure.message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ThreadNetworkInfoPage(host: DashboardIntegrationsPreviewFixtures.host(), datasetId: "01THREADHOME")
    }
}
