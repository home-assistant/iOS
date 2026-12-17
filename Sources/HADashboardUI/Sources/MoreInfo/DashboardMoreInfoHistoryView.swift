import HAKit
import SwiftUI

/// The details of an entity with nothing to control: what it reads, and what it read over the
/// last day. The app's side of the frontend's default more-info, which is a state row over the
/// entity's history.
///
/// A number is drawn as a line and anything else as a band of the states it went through.
struct DashboardMoreInfoHistoryView: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var history: [DashboardHistoryPoint]?
    @State private var activity: [HADashboardValue]?

    let entity: HAEntity
    let now: Date
    /// Opens the frontend's own history and logbook for the entity.
    var onShowMore: (() -> Void)?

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
            sectionHeader(context.strings.history)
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
                            label: context.presenter.stateName(point.state, of: entity),
                            color: Self.color(forState: point.state, of: entity, presenter: presenter)
                        )
                    }
                )], showsNames: false, showsSegmentLabels: true, showsAxis: true)
            }
            sectionHeader(context.strings.activity)
            activityList
        }
        .task(id: entity.entityId) {
            async let points = context.loadStateHistory(entity.entityId, Self.hours)
            async let events = context.loadLogbook([entity.entityId], Self.hours)
            history = await points
            activity = await events
        }
    }

    /// A section's title, with the way to the frontend's full version of it.
    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: DesignSystem.Spaces.one)
            if let onShowMore {
                Button(context.strings.showMore, action: onShowMore)
                    .font(.system(size: 14))
            }
        }
    }

    /// What the entity did over the last day, newest first, as the server's logbook tells it.
    @ViewBuilder private var activityList: some View {
        if let activity {
            if activity.isEmpty {
                Text(context.strings.logbookEmpty)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            } else {
                VStack(spacing: DesignSystem.Spaces.one) {
                    ForEach(Array(activity.prefix(Self.maximumEntries).enumerated()), id: \.offset) { _, event in
                        let state = event["state"]?.stringValue
                        HStack(spacing: DesignSystem.Spaces.one) {
                            Circle()
                                .fill(state.map {
                                    Self.color(forState: $0, of: entity, presenter: context.presenter)
                                } ?? Color.haDisabled)
                                .frame(width: Self.dotSize, height: Self.dotSize)
                            Text(
                                event["message"]?.stringValue
                                    ?? state.map { context.presenter.stateName($0, of: entity) } ?? ""
                            )
                            .font(.system(size: 14))
                            .lineLimit(1)
                            Spacer(minLength: DesignSystem.Spaces.one)
                            if let when = event["when"]?.doubleValue {
                                Text(Date(timeIntervalSince1970: when), format: .dateTime.hour().minute().second())
                                    .font(.system(size: 12))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        } else {
            ProgressView()
                .frame(maxWidth: .infinity)
        }
    }

    /// How many of the day's entries the details list before leaving the rest to the frontend.
    private static let maximumEntries = 10
    private static let dotSize: CGFloat = 8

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
        return EntityStateActivity.isActive(entityId: entity.entityId, state: state)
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
