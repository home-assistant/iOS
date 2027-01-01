import HADashboardUIKit
import SwiftUI

/// The badges of the energy dashboard's Now view: what the home draws and what flows into it at this
/// moment, and how full its batteries are. They change as the live meters do.
struct DashboardEnergyBadges: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var states: DashboardStateStore

    let badges: [EnergyBadge]
    let preferences: EnergyDashboardPreferences

    var body: some View {
        FlowLayout(spacing: DesignSystem.Spaces.one, centersRows: true) {
            ForEach(Array(badges.enumerated()), id: \.offset) { _, badge in
                view(of: badge)
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func view(of badge: EnergyBadge) -> some View {
        switch badge {
        case .powerTotal:
            HABadge(
                figures.power(watts: EnergyLiveReading.homePower(preferences, entity: states.entity)),
                icon: .homeLightningBoltIcon,
                label: strings.energyBadgePower,
                color: .haPrimary
            )
        case .gasTotal:
            HABadge(
                flow(of: .gas),
                icon: .fireIcon,
                label: strings.energyBadgeGasFlow,
                color: FrontendColors.energyGasColor.color
            )
        case .waterTotal:
            HABadge(
                flow(of: .water),
                icon: .waterIcon,
                label: strings.energyBadgeWaterFlow,
                color: FrontendColors.energyWaterColor.color
            )
        case let .batteryStateOfCharge(entityId, name, showsName):
            if let entity = states.entity(entityId) {
                let presenter = context.presenter
                HABadge(
                    presenter.text(
                        nil,
                        defaultParts: [.state(variant: nil)],
                        entityId: entityId,
                        entity: entity
                    ) ?? entity.state,
                    icon: presenter.icon(entityId: entityId, entity: entity),
                    label: showsName ? name ?? presenter.name(entityId: entityId, entity: entity) : nil,
                    color: presenter.entityBadgeColor(entity: entity, override: nil),
                    action: { context.run(.moreInfo(entityId: entityId)) }
                )
            }
        }
    }

    private var figures: DashboardEnergyFigures {
        DashboardEnergyFigures(presenter: context.presenter)
    }

    private func flow(of kind: EnergySourceKind) -> String {
        EnergyLiveReading.totalFlow(kind, preferences, entity: states.entity)
            .map { figures.flow($0.value, unit: $0.unit) } ?? figures.number(0, fractionDigits: 0 ... 0)
    }
}

#Preview {
    let context = DashboardPanelsPreviewFixtures.context
    DashboardEnergyBadges(
        states: context.states,
        badges: [.powerTotal, .gasTotal, .waterTotal],
        preferences: DashboardPanelsPreviewFixtures.energyPreferences
    )
    .padding()
    .environmentObject(context)
}
