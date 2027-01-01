#if os(tvOS)
import SwiftUI

/// The `statistic` card: one figure of an entity's long-term statistics over a period. Selecting it
/// opens the entity's details.
struct TVStatisticCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    /// The figure: `nil` until the server answered, `.some(nil)` when it has none.
    @State private var value: Double??
    @State private var metadata: DashboardStatisticMetadata?

    private let card: HADashboardStatisticCard
    /// The card's configuration as written, whose `period` is handed to the server.
    private let config: HADashboardValue

    /// `STATISTIC_CARD_DEFAULT_PERIOD`.
    private static let defaultPeriod: [String: HADashboardValue] = ["calendar": ["period": "month"]]

    init(card: HADashboardStatisticCard, config: HADashboardValue, entity: DashboardEntityObservable) {
        self.card = card
        self.config = config
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        Button {
            if !DashboardStatisticMetadata.isExternal(card.entity) {
                context.run(.moreInfo(entityId: card.entity))
            }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    TVCardText(
                        text: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                            ?? state.map { presenter.name(entityId: card.entity, entity: $0) }
                            ?? metadata?.name ?? card.entity,
                        isSecondary: true
                    )
                    .font(.system(size: 25))
                    .lineLimit(1)
                    Spacer(minLength: 0)
                    TVCardIcon(
                        icon: presenter.icon(entityId: card.entity, entity: state, override: card.icon),
                        size: 40
                    )
                    .opacity(0.6)
                }
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    TVCardText(text: value.map { $0.map(presenter.format) ?? "?" } ?? " ")
                        .font(.system(size: 60, weight: .semibold))
                    if let unit = unit(state?.attributes.dictionary["unit_of_measurement"] as? String) {
                        TVCardText(text: unit, isSecondary: true)
                            .font(.system(size: 32, weight: .medium))
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                if let type = card.statType, type != .unknown {
                    TVCardText(text: context.strings.statisticType(type).localizedCapitalized, isSecondary: true)
                        .font(.system(size: 25))
                }
            }
            .padding(TVDashboardMetrics.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(TVCardButtonStyle())
        .accessibilityElement(children: .combine)
        .task(id: card.entity) {
            metadata = await context.loadStatisticsMetadata([card.entity])[card.entity]
            while !Task.isCancelled {
                await load()
                try? await Task.sleep(for: .seconds(300))
            }
        }
    }

    private func unit(_ entityUnit: String?) -> String? {
        card.unit ?? entityUnit ?? metadata?.unit
    }

    /// Today for a card on the energy dashboard's dates, or the configured period, a month of the
    /// calendar by default.
    private var request: DashboardStatisticRequest {
        if card.usesEnergyDateSelection == true || card.period == .energyDateSelection {
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = context.presenter.timeZone
            let today = calendar.startOfDay(for: Date())
            return DashboardStatisticRequest(
                statisticId: card.entity,
                start: today,
                end: calendar.date(byAdding: .day, value: 1, to: today) ?? today
            )
        }
        return DashboardStatisticRequest(
            statisticId: card.entity,
            period: config["period"]?.objectValue ?? Self.defaultPeriod
        )
    }

    private func load() async {
        guard let type = card.statType, type != .unknown, !card.entity.isEmpty else {
            value = .some(nil)
            return
        }
        let figures = await context.loadStatisticDuringPeriod(request)
        guard !Task.isCancelled else {
            return
        }
        value = .some(figures?[type.rawValue])
    }
}

#Preview {
    TVStatisticCardView(
        card: HADashboardStatisticCard(value: ["entity": "sensor.temperature", "stat_type": "mean"]),
        config: [:],
        entity: TVDashboardPreviewFixtures.context.states.observable(for: "sensor.temperature")
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
