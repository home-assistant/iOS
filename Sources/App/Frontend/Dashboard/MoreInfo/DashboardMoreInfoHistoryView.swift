import HAKit
import Shared
import SwiftUI

/// The details of an entity with nothing to control: what it reads, and what it read over the
/// last day. The app's side of the frontend's default more-info, which is a state row over the
/// entity's history.
///
/// A number is drawn as a line and anything else as a band of the states it went through.
struct DashboardMoreInfoHistoryView: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var history: [DashboardHistoryPoint]?

    let entity: HAEntity
    let now: Date

    /// How far back the frontend's dialog looks.
    private static let hours = 24

    var body: some View {
        let presenter = context.presenter
        let name = presenter.name(entityId: entity.entityId, entity: entity)
        let points = history ?? []
        let numbers = points.compactMap { point in
            Double(point.state).map { HAChartSeries.Point(date: point.date, value: $0) }
        }
        // A sensor that was unavailable for a while is still a line; an entity that is words is not.
        let isNumeric = Double(entity.state) != nil || (!numbers.isEmpty && numbers.count * 2 >= points.count)
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
            HAMoreInfoStateCard(
                name: name,
                icon: presenter.icon(entityId: entity.entityId, entity: entity),
                color: presenter.color(entity: entity),
                lastChanged: entity.lastChanged,
                now: now
            ) {
                Text(presenter.stateText(entity))
            }
            if history == nil {
                ProgressView()
                    .frame(maxWidth: .infinity)
            } else if isNumeric, !numbers.isEmpty {
                // A reading that has not changed all day is still a line: the point it has now
                // ends it.
                HAHistoryChart(
                    series: [HAChartSeries(
                        id: entity.entityId,
                        name: name,
                        points: numbers + [HAChartSeries.Point(date: now, value: numbers[numbers.count - 1].value)]
                    )],
                    isStepped: false,
                    showsArea: true
                )
            } else if !isNumeric, !points.isEmpty {
                HAHistoryTimeline(rows: [HAHistoryTimeline.Row(
                    id: entity.entityId,
                    name: name,
                    segments: points.enumerated().map { index, point in
                        HATimelineSegment(
                            start: point.date,
                            end: index + 1 < points.count ? points[index + 1].date : now,
                            label: Domain.localizedState(for: point.state, domain: entity.domain).leadingCapitalized,
                            color: Self.color(forState: point.state, of: entity, presenter: presenter)
                        )
                    }
                )])
            }
        }
        .task(id: entity.entityId) {
            history = await context.loadStateHistory(entity.entityId, Self.hours)
        }
    }

    /// The colour of a stretch of the band: the theme's for that state when it has one, else
    /// whether the state counts as active.
    private static func color(
        forState state: String,
        of entity: HAEntity,
        presenter: DashboardEntityPresenter
    ) -> Color {
        if Domain.State.unreadable.contains(state: state) {
            return Color.haDisabled.opacity(0.2)
        }
        if let color = FrontendColors(rawValue: "--state-\(entity.domain)-\(state)-color")?.color {
            return color
        }
        return EntityStateActive.isActive(domain: entity.domain, state: state)
            ? FrontendColors.stateActiveColor.color
            : Color.haDisabled.opacity(0.5)
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("sensor.living_room_temperature") {
        DashboardMoreInfoHistoryView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
