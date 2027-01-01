#if os(tvOS)
import HAKit
import SwiftUI

extension TVGraph {
    /// The graph of a `history-graph` card: a plot for each unit its entities read in, and a band for
    /// each of the others, split as the frontend splits them (``HistoryChartGroups``).
    @MainActor
    static func history(
        _ history: [String: [DashboardHistoryPoint]],
        of card: HADashboardHistoryGraphCard,
        in interval: DateInterval,
        context: DashboardContext,
        theme: ResolvedTheme
    ) -> TVGraph {
        let presenter = context.presenter
        let entityIds = card.entities.map(\.entity)
        let groups = HistoryChartGroups(
            entityIds: entityIds,
            splitsDeviceClasses: card.splitsDeviceClasses == true,
            entity: context.states.entity
        )
        func name(_ entityId: String) -> String {
            let entity = context.states.entity(entityId)
            return presenter.text(
                card.entities.first { $0.entity == entityId }?.name,
                defaultParts: [],
                entityId: entityId,
                entity: entity
            ) ?? presenter.name(entityId: entityId, entity: entity)
        }

        let plots = groups.lines.map { group in
            let series = group.entityIds.enumerated().compactMap { index, entityId -> Series? in
                let points = HistoryThinning.thin((history[entityId] ?? []).compactMap { point in
                    Double(point.state).map { Point(date: point.date, value: $0) }
                }) { $0.value }
                guard let last = points.last else {
                    return nil
                }
                let configured = card.entities.first { $0.entity == entityId }?.color
                return Series(
                    id: entityId,
                    name: name(entityId),
                    color: theme.color(named: configured) ?? theme.graphColor(index),
                    // The reading it has now goes on to the end.
                    points: points + [Point(date: interval.end, value: last.value)]
                )
            }
            return Plot(
                id: group.entityIds.joined(separator: ","),
                unit: group.unit,
                kind: .steps,
                series: series,
                bounds: Bounds(
                    minimum: card.minYAxis,
                    maximum: card.maxYAxis,
                    fitsValues: card.fitsYData == true,
                    isLogarithmic: card.usesLogarithmicScale == true
                ),
                legend: card.showsNames == false ? [] : series.map { line in
                    LegendItem(
                        id: line.id,
                        name: line.name,
                        color: line.color,
                        value: context.states.entity(line.id).map(presenter.stateText)
                    )
                }
            )
        }
        var colors = TVTimelineColor(theme: theme)
        let timelines = groups.timeline.compactMap { entityId -> Timeline? in
            guard let entity = context.states.entity(entityId), let read = history[entityId], !read.isEmpty else {
                return nil
            }
            // The server also says when only an attribute changed, which is no other state.
            let points = read.enumerated()
                .filter { $0.offset == 0 || read[$0.offset - 1].state != $0.element.state }
                .map(\.element)
            return Timeline(
                id: entityId,
                name: name(entityId),
                stretches: points.enumerated().compactMap { index, point in
                    let end = index + 1 < points.count ? points[index + 1].date : interval.end
                    guard end > point.date else {
                        return nil
                    }
                    return Timeline.Stretch(
                        interval: DateInterval(start: point.date, end: end),
                        label: presenter.stateName(point.state, of: entity),
                        color: colors.color(forState: point.state, of: entity)
                    )
                }
            )
        }
        return TVGraph(
            interval: interval,
            plots: plots.filter { !$0.series.isEmpty },
            timelines: timelines,
            step: interval.duration / 96
        )
    }
}
#endif
