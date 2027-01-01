import SwiftUI

/// The `statistic` card: one figure of an entity's long-term statistics (its average, lowest,
/// highest or change) over a period, as the entity card writes a state. The frontend's
/// `hui-statistic-card`.
///
/// The period is the configuration's (`calendar`, `fixed_period` or `rolling_window`), handed to
/// the server as written. A card that follows the energy dashboard's dates is drawn over today: a
/// dashboard has no period of its own to follow.
struct DashboardStatisticCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @Environment(\.dashboardNow) private var fixedNow
    /// The figure: `nil` until the server answered, `.some(nil)` when it has none.
    @State private var value: Double??
    @State private var metadata: DashboardStatisticMetadata?

    private let card: HADashboardStatisticCard
    /// The card's configuration as written, whose `period` is handed to the server.
    private let config: HADashboardValue

    /// `STATISTIC_CARD_DEFAULT_PERIOD`.
    static let defaultPeriod: [String: HADashboardValue] = ["calendar": ["period": "month"]]
    /// The frontend asks again every five minutes.
    private static let refreshInterval: Duration = .seconds(300)

    init(card: HADashboardStatisticCard, config: HADashboardValue, entity: DashboardEntityObservable) {
        self.card = card
        self.config = config
        self.entity = entity
    }

    private var isExternal: Bool {
        DashboardStatisticMetadata.isExternal(card.entity)
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let name = presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
            ?? state.map { presenter.name(entityId: card.entity, entity: $0) }
            ?? metadata?.name ?? card.entity
        HAStatisticCard(
            name: name,
            icon: presenter.icon(entityId: card.entity, entity: state, override: card.icon),
            color: FrontendColors.stateIconColor.color,
            value: value.map { $0.map(presenter.format) ?? "?" } ?? "",
            unit: card.unit ?? state.flatMap { DashboardEntityAttributes($0).string("unit_of_measurement") }
                ?? metadata?.unit,
            onTap: isExternal ? nil : { context.run(.moreInfo(entityId: card.entity)) }
        )
        .task(id: "\(card.entity)|\(card.statType?.rawValue ?? "")|\(fixedNow?.timeIntervalSince1970 ?? 0)") {
            metadata = await context.loadStatisticsMetadata([card.entity])[card.entity]
            while !Task.isCancelled {
                await load()
                try? await Task.sleep(for: Self.refreshInterval)
            }
        }
    }

    /// What the server is asked for: today on the energy dashboard's dates, or the configured
    /// period, a month of the calendar by default.
    private var request: DashboardStatisticRequest {
        if card.usesEnergyDateSelection == true || card.period == .energyDateSelection {
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = context.presenter.timeZone
            let today = calendar.startOfDay(for: fixedNow ?? Date())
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
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: """
    type: statistic
    entity: sensor.living_room_temperature
    stat_type: mean
    period:
      calendar:
        period: month
    """))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
