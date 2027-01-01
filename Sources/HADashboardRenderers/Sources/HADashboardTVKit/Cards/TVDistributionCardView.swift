#if os(tvOS)
import SwiftUI

/// The `distribution` card: how a total splits between its entities now, as one bar.
struct TVDistributionCardView: View {
    private struct Share: Identifiable {
        let id: String
        let value: Double
        let item: TVGraph.LegendItem
    }

    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var states: DashboardStateStore

    private let card: HADashboardDistributionCard

    init(card: HADashboardDistributionCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        TVPanel {
            VStack(alignment: .leading, spacing: 18) {
                if let title = card.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                }
                if let message {
                    TVCardText(text: message, isSecondary: true)
                        .font(.system(size: 27))
                } else {
                    bar
                    TVGraphLegend(items: shares.map(\.item), isLine: false)
                }
            }
        }
    }

    private var bar: some View {
        let parts = shares.filter { $0.value > 0 }
        let total = parts.reduce(0) { $0 + $1.value }
        return GeometryReader { geometry in
            HStack(spacing: Self.gap) {
                ForEach(parts) { part in
                    let room = geometry.size.width - Self.gap * CGFloat(parts.count - 1)
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(part.item.color)
                        .frame(width: max(room * part.value / total, 0))
                }
            }
        }
        .frame(height: 40)
    }

    private static let gap: CGFloat = 4

    /// Why there is no bar, when there is none.
    private var message: String? {
        let entityIds = card.entities.map(\.entity)
        if entityIds.isEmpty {
            return context.strings.distributionAddEntities
        }
        switch DistributionRules.mismatch(of: entityIds, entity: states.entity) {
        case let .domains(domains):
            return context.strings.distributionDomainMismatch(domains.joined(separator: ", "))
        case let .deviceClasses(classes):
            return context.strings.distributionDeviceClassMismatch(classes.joined(separator: ", "))
        case nil:
            return shares.contains { $0.value > 0 } ? nil : context.strings.distributionNoData
        }
    }

    private var shares: [Share] {
        let presenter = context.presenter
        return card.entities.enumerated().map { index, configured in
            let entity = states.entity(configured.entity)
            return Share(
                id: configured.entity,
                value: entity.flatMap(DistributionRules.value(of:)) ?? 0,
                item: TVGraph.LegendItem(
                    id: configured.entity,
                    name: presenter.text(configured.name, defaultParts: [], entityId: configured.entity, entity: entity)
                        ?? presenter.name(entityId: configured.entity, entity: entity),
                    color: theme.color(named: configured.color) ?? theme.graphColor(index),
                    value: entity.map(presenter.stateText)
                )
            )
        }
    }
}

#Preview {
    TVDistributionCardView(
        card: HADashboardDistributionCard(value: ["title": "Now", "entities": ["sensor.temperature"]]),
        states: TVDashboardPreviewFixtures.context.states
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
