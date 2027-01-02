import HADashboardUIKit
import SwiftUI

/// The card of a flow diagram: where electricity, gas or water came from, and where it went.
/// A tap on what has an entity opens its details.
struct DashboardEnergySankeyCard: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext

    let title: String
    let sankey: EnergySankey
    /// What it says where nothing flowed.
    let noDataText: String
    let labels: DashboardEnergyLabels
    /// Writes how much goes through a node.
    let figure: (Double) -> String

    /// The room each node of the fullest column has, and what a diagram is at least and at most.
    private static let nodeHeight: CGFloat = 30
    private static let heights: ClosedRange<CGFloat> = 200 ... 400

    var body: some View {
        HAEnergyGraphCard(title: title, noDataText: sankey.isEmpty ? noDataText : nil) {
            EmptyView()
        } content: {
            if sankey.isEmpty {
                Color.clear.frame(height: Self.heights.lowerBound)
            } else {
                HASankeyChart(
                    nodes: nodes,
                    links: sankey.links.map { HASankeyLink(source: $0.source, target: $0.target, value: $0.value) },
                    height: height
                ) { node in
                    if let entityId = sankey.node(node.id)?.entityId {
                        context.run(.moreInfo(entityId: entityId))
                    }
                }
            }
        }
    }

    private var height: CGFloat {
        let fullest = sankey.columns.map(\.count).max() ?? 0
        return min(max(CGFloat(fullest) * Self.nodeHeight, Self.heights.lowerBound), Self.heights.upperBound)
    }

    var nodes: [HASankeyNode] {
        sankey.columns.enumerated().flatMap { column, nodes in
            nodes.map { node in
                HASankeyNode(
                    id: node.id,
                    value: node.value,
                    column: column,
                    label: node.label.map(labels.text) ?? strings.energyGraphOther,
                    color: DashboardEnergyColors.color(node.tint),
                    valueText: figure(node.value),
                    isTappable: node.entityId.flatMap(context.states.entity) != nil
                )
            }
        }
    }
}

#Preview {
    let context = DashboardPanelsPreviewFixtures.context
    let preferences = DashboardPanelsPreviewFixtures.energyPreferences
    DashboardEnergySankeyCard(
        title: "Energy flow",
        sankey: .energy(
            preferences: preferences,
            changes: DashboardPanelsPreviewFixtures.energyChanges(
                of: preferences.referencedStatistics(),
                from: DashboardPanelsPreviewFixtures.morning.start,
                to: DashboardPanelsPreviewFixtures.morning.end,
                step: .hour
            )
        ),
        noDataText: "There is no data for this period.",
        labels: DashboardEnergyLabels(
            context: context,
            metadata: DashboardPanelsPreviewFixtures.energyMetadata,
            strings: DashboardPanelStrings()
        ),
        figure: { DashboardEnergyFigures(presenter: context.presenter).amount($0, unit: "kWh") }
    )
    .padding()
    .environmentObject(context)
}
