#if os(tvOS)
import SwiftUI

/// The `history-graph` card: what its entities went through over the last hours.
struct TVHistoryGraphCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let card: HADashboardHistoryGraphCard

    /// `DEFAULT_HOURS_TO_SHOW`.
    private static let defaultHours: Double = 24

    var body: some View {
        TVGraphCard(
            title: card.title,
            range: TVGraphRange(hours: card.hoursToShow.flatMap { $0 > 0 ? $0 : nil } ?? Self.defaultHours),
            ranges: TVGraphRange.history,
            refreshInterval: .seconds(60),
            loadingText: context.strings.historyLoading,
            emptyText: context.strings.historyEmpty,
            load: load
        )
        .id(card.entities.map(\.entity))
    }

    /// Reads each entity's states over the range. The host answers in whole hours: what came before the
    /// range is cut.
    private func load(_ range: TVGraphRange) async -> TVGraph {
        let end = Date()
        let interval = DateInterval(start: end.addingTimeInterval(-range.hours * 3600), end: end)
        var history: [String: [DashboardHistoryPoint]] = [:]
        for entityId in card.entities.map(\.entity) where history[entityId] == nil {
            let points = await context.loadStateHistory(entityId, Int(range.hours.rounded(.up)))
            history[entityId] = DashboardHistoryPoint.clipped(points, from: interval.start)
        }
        return TVGraph.history(history, of: card, in: interval, context: context, theme: theme)
    }
}

#Preview {
    TVHistoryGraphCardView(card: HADashboardHistoryGraphCard(value: ["entities": ["sensor.temperature"]]))
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
