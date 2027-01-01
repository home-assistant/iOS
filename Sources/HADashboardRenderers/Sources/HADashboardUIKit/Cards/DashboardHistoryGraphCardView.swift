import SwiftUI

/// The `history-graph` card: what its entities went through over the last hours, as the history
/// page draws it (a timeline of states, then a line chart per unit), under a title that opens the
/// page on them. The frontend's `hui-history-graph-card`.
struct DashboardHistoryGraphCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardNow) private var fixedNow
    @State private var history: [String: [DashboardHistoryPoint]]?
    /// When what is drawn was read: where its charts end.
    @State private var readAt: Date?

    let card: HADashboardHistoryGraphCard

    /// `DEFAULT_HOURS_TO_SHOW`.
    static let defaultHours: Double = 24
    /// About as many round times as the frontend's axis fits on a card on a phone.
    static let tickCount = 3
    /// The frontend redraws the graph every minute, for its axis to keep up with the time.
    private static let refreshInterval: Duration = .seconds(60)

    private var hours: Double {
        card.hoursToShow.flatMap { $0 > 0 ? $0 : nil } ?? Self.defaultHours
    }

    private var entityIds: [String] {
        card.entities.map(\.entity)
    }

    var body: some View {
        HAHistoryGraphCard(
            title: card.title,
            linkLabel: context.strings.history,
            onOpenLink: card.title == nil ? nil : openHistory
        ) {
            charts
        }
        .task(id: "\(entityIds)|\(hours)|\(fixedNow?.timeIntervalSince1970 ?? 0)") {
            while !Task.isCancelled {
                await load()
                try? await Task.sleep(for: Self.refreshInterval)
            }
        }
    }

    @ViewBuilder private var charts: some View {
        if let history, let readAt {
            if history.values.allSatisfy(\.isEmpty) {
                message(context.strings.historyEmpty)
            } else {
                DashboardHistoryCharts(
                    entityIds: entityIds,
                    history: history,
                    interval: DateInterval(start: start(at: readAt), end: readAt),
                    now: readAt,
                    options: options
                )
            }
        } else {
            message(context.strings.historyLoading)
        }
    }

    /// `.info`: a line of text where the charts go, 60 points tall.
    private func message(_ text: String) -> some View {
        Text(text)
            .haFont(.system(size: 14))
            .haTextStyle(.primary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 60)
    }

    /// What the card's configuration changes of the page's charts.
    private var options: DashboardHistoryChartOptions {
        var names: [String: String] = [:]
        var colors: [String: Color] = [:]
        for entity in card.entities {
            // Only a name the configuration gives replaces the charts' own.
            if let content = entity.name, let name = context.presenter.text(
                content,
                defaultParts: [],
                entityId: entity.entity,
                entity: context.states.entity(entity.entity)
            ) {
                names[entity.entity] = name
            }
            if let color = DashboardColor.color(named: entity.color) {
                colors[entity.entity] = color
            }
        }
        return DashboardHistoryChartOptions(
            names: names,
            colors: colors,
            showsNames: card.showsNames != false,
            namesBesideTimeline: card.labelPosition != .below,
            minimumValue: card.minYAxis,
            maximumValue: card.maxYAxis,
            fitsValues: card.fitsYData == true,
            isLogarithmic: card.usesLogarithmicScale == true,
            splitsDeviceClasses: card.splitsDeviceClasses == true,
            approximateTickCount: Self.tickCount
        )
    }

    private func start(at now: Date) -> Date {
        now.addingTimeInterval(-hours * 3600)
    }

    /// The history page, on the card's entities over its hours, as the title's link opens it.
    private func openHistory() {
        let address = HistoryPageAddress(entityIds: entityIds, start: start(at: fixedNow ?? Date()))
        context.perform(.navigate(path: address.address(panel: .history)))
    }

    /// Reads each entity's states over the card's hours. The host answers in whole hours: what
    /// came before the card's start is cut, the state the entity was in then starting the band.
    private func load() async {
        let now = fixedNow ?? Date()
        let start = start(at: now)
        let wholeHours = Int(hours.rounded(.up))
        var loaded: [String: [DashboardHistoryPoint]] = [:]
        for entityId in entityIds where loaded[entityId] == nil {
            let points = await context.loadStateHistory(entityId, wholeHours)
            loaded[entityId] = DashboardHistoryPoint.clipped(points, from: start)
        }
        guard !Task.isCancelled else {
            return
        }
        history = loaded
        readAt = now
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: """
    type: history-graph
    title: Living room
    entities:
      - sensor.living_room_temperature
      - light.ceiling
    """))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
