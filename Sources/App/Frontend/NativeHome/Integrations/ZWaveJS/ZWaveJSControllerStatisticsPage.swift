import HADashboardPanelsKit
import Shared
import SwiftUI

/// The controller's statistics (`zwave_js-controller-statistics`), followed over their
/// subscription for as long as the page is shown: each figure with what it counts and its number,
/// `0` until the controller says.
struct ZWaveJSControllerStatisticsPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    private let entryId: String
    @State private var statistics: ZWaveJSControllerStatistics?

    init(host: Host, entryId: String) {
        self.host = host
        self.entryId = entryId
    }

    var body: some View {
        Group {
            if let statistics {
                IntegrationPageScroll {
                    HAGroupedList {
                        ForEach(ZWaveJSControllerStatistics.Figure.allCases, id: \.self) { figure in
                            let words = ZWaveJSWords.statistic(figure)
                            HStack(spacing: DesignSystem.Spaces.two) {
                                HAListItemText(
                                    headline: words.label,
                                    supportingText: words.tooltip,
                                    wrapsSupportingText: true
                                )
                                .frame(maxWidth: .infinity, alignment: .leading)
                                Text((statistics[figure] ?? 0).formatted(.number.locale(locale)))
                                    .monospacedDigit()
                            }
                            .haFont(.system(size: 14))
                            .padding(DesignSystem.Spaces.oneAndHalf)
                            .haThemedText()
                            .background(Color.haCardBackground)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
            } else {
                DashboardSystemLoadingView(failure: nil)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZwaveJsNavigationStatistics)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: entryId) {
            for await message in host.integrationsEvents(.zwaveJS(.controllerStatistics(entryId: entryId))) {
                statistics = ZWaveJSControllerStatistics(value: message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ZWaveJSControllerStatisticsPage(
            host: DashboardIntegrationsPreviewFixtures.host(),
            entryId: DashboardZWaveJSPreviewFixtures.entryId
        )
    }
}
