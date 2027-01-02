import HADashboardUIKit
import SwiftUI

/// The flow diagrams of this moment (`power-sankey`, `water-flow-sankey` and `gas-flow-sankey`), which
/// change as the live meters do.
struct DashboardEnergyLiveSankeyCard: View {
    enum Flow {
        case power
        case water
        case gas
    }

    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var states: DashboardStateStore

    let flow: Flow
    let title: String
    let preferences: EnergyDashboardPreferences
    let grouping: EnergySankeyGrouping
    let labels: DashboardEnergyLabels

    var body: some View {
        let figures = DashboardEnergyFigures(presenter: labels.context.presenter)
        DashboardEnergySankeyCard(
            title: title,
            sankey: sankey,
            noDataText: strings.energyGraphNoData,
            labels: labels,
            figure: flow == .power ? figures.power(watts:) : figures.flow(litresPerMinute:)
        )
    }

    private var sankey: EnergySankey {
        switch flow {
        case .power:
            .power(
                preferences: preferences,
                reading: { EnergyLiveReading.watts(states.entity($0)) },
                grouping: grouping
            )
        case .water, .gas:
            .flow(
                flow == .water ? .water : .gas,
                preferences: preferences,
                reading: { EnergyLiveReading.flow(states.entity($0)) },
                grouping: grouping
            )
        }
    }
}

#Preview {
    let context = DashboardPanelsPreviewFixtures.context
    DashboardEnergyLiveSankeyCard(
        states: context.states,
        flow: .power,
        title: "Current power flow",
        preferences: DashboardPanelsPreviewFixtures.energyPreferences,
        grouping: EnergySankeyGrouping(),
        labels: DashboardEnergyLabels(context: context, metadata: [:], strings: DashboardPanelStrings())
    )
    .padding()
    .environmentObject(context)
}
