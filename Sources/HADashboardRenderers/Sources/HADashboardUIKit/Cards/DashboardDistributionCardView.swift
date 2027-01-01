import SwiftUI

/// The `distribution` card: how a total splits between its entities now, as one bar with a
/// legend that can leave an entity out. The frontend's `hui-distribution-card`.
struct DashboardDistributionCardView: View {
    @EnvironmentObject private var context: DashboardContext
    /// A distribution follows as many entities as it lists, so it is redrawn with the dashboard's
    /// aggregate cards rather than for each entity.
    @ObservedObject private var states: DashboardStateStore
    @State private var hidden: Set<String> = []
    @State private var isExpanded: Bool

    private let card: HADashboardDistributionCard

    init(card: HADashboardDistributionCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
        self._isExpanded = State(initialValue: card.expandsLegend == true)
    }

    private var entityIds: [String] {
        card.entities.map(\.entity)
    }

    var body: some View {
        let found = entityIds.filter { states.entity($0) != nil }
        if !card.entities.isEmpty, found.isEmpty {
            // `hui-warning`, one line for each entity not found.
            HAMessageCard(
                header: card.title ?? entityIds.joined(separator: ", "),
                message: context.strings.entityNotFound
            )
        } else if let mismatch = DistributionRules.mismatch(of: entityIds, entity: states.entity) {
            HAAlertView(alertType: .error) {
                Text(message(for: mismatch))
            } action: {
                EmptyView()
            }
        } else {
            HADistributionCard(
                title: card.title,
                segments: segments,
                emptyMessage: context.strings.distributionAddEntities,
                noDataMessage: context.strings.distributionNoData,
                hiddenSegmentIDs: hidden,
                isExpanded: isExpanded,
                moreLabel: { "\(context.strings.legendMore) (\($0))" },
                lessLabel: context.strings.legendLess,
                onToggleExpanded: { isExpanded.toggle() },
                onLegendTap: { segment in
                    if hidden.contains(segment.id) {
                        hidden.remove(segment.id)
                    } else {
                        hidden.insert(segment.id)
                    }
                },
                onSegmentTap: { segment in context.run(.moreInfo(entityId: segment.id)) }
            )
        }
    }

    private func message(for mismatch: DistributionRules.Mismatch) -> String {
        switch mismatch {
        case let .domains(domains):
            context.strings.distributionDomainMismatch(domains.joined(separator: ", "))
        case let .deviceClasses(classes):
            context.strings.distributionDeviceClassMismatch(classes.joined(separator: ", "))
        }
    }

    /// Every entity, in order: its share of the bar (nothing for one at nothing, not found or not
    /// a number), its colour, its name and its state.
    private var segments: [HABarSegment] {
        let presenter = context.presenter
        return card.entities.enumerated().map { index, configured in
            let entity = states.entity(configured.entity)
            let name = entity.map { entity in
                presenter.text(configured.name, defaultParts: [], entityId: configured.entity, entity: entity)
                    ?? presenter.name(entityId: configured.entity, entity: entity)
            } ?? configured.entity
            return HABarSegment(
                id: configured.entity,
                value: entity.flatMap(DistributionRules.value(of:)) ?? 0,
                color: DashboardColor.color(named: configured.color) ?? .haGraph(index),
                label: name,
                formattedValue: entity.map(presenter.stateText)
            )
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: """
    type: distribution
    title: Living room
    entities:
      - sensor.remote_battery
      - sensor.printer_ink
    """))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
