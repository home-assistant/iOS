import HAKit
import SwiftUI

/// What an entity read over the last day and what it did, under its own row: the app's side of
/// the frontend's `ha-more-info-history` and `ha-more-info-logbook`.
///
/// A number is drawn as a line and anything else as a band of the states it went through. Which
/// of the two sections an entity gets is the frontend's rule (`ha-more-info-info`): neither for a
/// domain whose details are a design of its own, and no list of changes for a number, which
/// changes all the time.
struct DashboardMoreInfoHistorySections: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var history: [DashboardHistoryPoint]?
    /// The recorder's statistics of the entity, when it keeps any: what its history is then
    /// drawn from, as in the frontend.
    @State private var statistics: [DashboardStatisticsPoint]?
    @State private var activity: [HADashboardValue]?

    let entity: HAEntity
    let now: Date
    /// Whether the sections are a screen of their own, which the history button of a domain with
    /// its own details opens: the domain's details then do not keep them out.
    var isOwnScreen = false

    /// How far back the frontend's dialog looks.
    private static let hours = 24

    /// `isNumericEntity`: a domain of numbers, or an entity with a unit or a state class.
    static func isNumeric(_ entity: HAEntity) -> Bool {
        let attributes = entity.attributes.dictionary
        return Domain(entityId: entity.entityId)?.hasNumericState == true
            || attributes["unit_of_measurement"] != nil || attributes["state_class"] != nil
    }

    /// `computeShowHistoryComponent`, under the details of a domain without details of its own
    /// or, `onOwnScreen`, for any domain.
    static func showsHistory(for entity: HAEntity, onOwnScreen: Bool = false) -> Bool {
        let domain = Domain(entityId: entity.entityId)
        return (onOwnScreen || domain?.hasOwnDetails != true) && domain?.hidesHistoryInDetails != true
    }

    /// `computeShowLogBookComponent`, under the same condition.
    static func showsActivity(for entity: HAEntity, onOwnScreen: Bool = false) -> Bool {
        let domain = Domain(entityId: entity.entityId)
        guard onOwnScreen || domain?.hasOwnDetails != true, domain?.hidesHistoryInDetails != true else {
            return false
        }
        return domain?.isContinuous != true && !(domain == .sensor && isNumeric(entity))
    }

    /// `_shouldShowHistory`: whether an entity's details have a button to a screen of its history,
    /// which a domain with details of its own has when there is any history to show.
    static func hasOwnScreen(for entity: HAEntity) -> Bool {
        Domain(entityId: entity.entityId)?.hasOwnDetails == true
            && (showsHistory(for: entity, onOwnScreen: true) || showsActivity(for: entity, onOwnScreen: true))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            if Self.showsHistory(for: entity, onOwnScreen: isOwnScreen) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    HAMoreInfoSectionHeader(
                        title: context.strings.history,
                        // Drawn from statistics, the line is five minutes to a point.
                        subtitle: statistics == nil ? nil : context.strings.historyAggregate,
                        linkTitle: context.strings.showMore,
                        // The history page has no native version yet.
                        onOpenLink: { context.perform(.unavailable(.historyPage)) }
                    )
                    chart
                }
            }
            if Self.showsActivity(for: entity, onOwnScreen: isOwnScreen) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    HAMoreInfoSectionHeader(
                        title: context.strings.activity,
                        linkTitle: context.strings.showMore,
                        onOpenLink: { context.perform(.unavailable(.activityPage)) }
                    )
                    activityList
                }
            }
        }
        .task(id: entity.entityId) {
            let start = ContinuousClock.now
            async let events = loadActivity()
            // `_getStateHistory`: a sensor with statistics is drawn from them, and its states
            // are not asked for.
            let loadedStatistics = await loadStatistics()
            let loadedPoints = loadedStatistics == nil ? await loadHistory() : []
            let loadedEvents = await events
            if isOwnScreen {
                // The screen was pushed: what came back while it slides in waits for it.
                await DashboardPushTransition.settle(since: start)
            }
            statistics = loadedStatistics
            history = loadedPoints
            activity = loadedEvents
        }
    }

    private func loadHistory() async -> [DashboardHistoryPoint] {
        guard Self.showsHistory(for: entity, onOwnScreen: isOwnScreen) else { return [] }
        return await context.loadStateHistory(entity.entityId, Self.hours)
    }

    private func loadStatistics() async -> [DashboardStatisticsPoint]? {
        guard Self.showsHistory(for: entity, onOwnScreen: isOwnScreen), DashboardStatisticsPoint.areKept(
            for: entity.entityId,
            attributes: entity.attributes.dictionary,
            components: context.hass.components
        ) else {
            return nil
        }
        return await context.loadStatistics(entity.entityId, Self.hours)
    }

    private func loadActivity() async -> [HADashboardValue] {
        guard Self.showsActivity(for: entity, onOwnScreen: isOwnScreen) else { return [] }
        return await context.loadLogbook([entity.entityId], Self.hours)
    }

    @ViewBuilder private var chart: some View {
        let presenter = context.presenter
        let name = presenter.name(entityId: entity.entityId, entity: entity)
        let points = history ?? []
        // From statistics, a point is the average of its five minutes, where they begin.
        let numbers = statistics.map { statistics in
            statistics.compactMap { point in
                point.value.map { HAChartSeries.Point(date: point.start, value: $0) }
            }
        } ?? points.compactMap { point in
            Double(point.state).map { HAChartSeries.Point(date: point.date, value: $0) }
        }
        let spreads = (statistics ?? []).compactMap { point -> HAChartSeries.Range? in
            guard let low = point.min, let high = point.max else {
                return nil
            }
            return HAChartSeries.Range(date: point.start, low: low, high: high)
        }
        // A reading that never moved inside its five minutes has no band to draw.
        let ranges = spreads.contains { $0.low != $0.high } ? spreads : []
        if history == nil {
            ProgressView()
                .frame(maxWidth: .infinity)
        } else if Self.isNumeric(entity) {
            if !numbers.isEmpty {
                // A reading that has not changed all day is still a line: the point it has now
                // ends it.
                HAHistoryChart(
                    series: [HAChartSeries(
                        id: entity.entityId,
                        name: name,
                        color: FrontendColors.color1.color,
                        points: numbers + [HAChartSeries.Point(date: now, value: numbers[numbers.count - 1].value)],
                        ranges: ranges
                    )],
                    isStepped: false,
                    height: Self.chartHeight,
                    timeZone: presenter.timeZone,
                    unit: DashboardEntityAttributes(entity).string("unit_of_measurement"),
                    axisLabel: { presenter.axisText($0, spanning: now.timeIntervalSince(numbers[0].date)) },
                    isAxisLabelEmphasized: {
                        presenter.isAxisTextEmphasized($0, spanning: now.timeIntervalSince(numbers[0].date))
                    }
                )
                .padding(.top, Self.chartTopMargin)
            }
        } else if let first = points.first {
            let span = now.timeIntervalSince(first.date)
            HAHistoryTimeline(
                rows: [HAHistoryTimeline.Row(
                    id: entity.entityId,
                    name: name,
                    segments: points.enumerated().map { index, point in
                        HATimelineSegment(
                            start: point.date,
                            end: index + 1 < points.count ? points[index + 1].date : now,
                            label: presenter.stateName(point.state, of: entity),
                            color: HistoryTimelineColor.color(forState: point.state, of: entity)
                        )
                    }
                )],
                // `const height = 20`, drawn square and on nothing.
                rowHeight: 20,
                showsNames: false,
                showsSegmentLabels: true,
                showsAxis: true,
                cornerRadius: .zero,
                showsTrack: false,
                timeZone: presenter.timeZone,
                axisLabel: { presenter.axisText($0, spanning: span) },
                isAxisLabelEmphasized: { presenter.isAxisTextEmphasized($0, spanning: span) }
            )
            // The chart's own margins around the band and its axis.
            .padding(.leading, Self.timelineLeadingMargin)
            .padding(.top, Self.timelineTopMargin)
            .padding(.bottom, DesignSystem.Spaces.half)
        }
    }

    /// What the entity did over the last day, newest first, as the server's logbook tells it:
    /// a line per change under the day it happened on.
    @ViewBuilder private var activityList: some View {
        if let activity {
            if activity.isEmpty {
                Text(context.strings.logbookEmpty)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .frame(maxWidth: .infinity)
                    .padding(.top, Self.listTopMargin)
            } else {
                let entries = Array(activity.prefix(Self.maximumEntries))
                let userNames = LogbookCause.userNames(in: context.states.all)
                VStack(alignment: .leading, spacing: .zero) {
                    ForEach(Array(entries.enumerated()), id: \.offset) { index, event in
                        let when = event["when"]?.doubleValue.map(Date.init(timeIntervalSince1970:))
                        if let when, index == 0 || !isSameDay(when, entries[index - 1]) {
                            Text(dayHeader(for: when))
                                .font(.system(size: 14, weight: .medium))
                                .padding(.top, Self.listTopMargin)
                        }
                        let state = event["state"]?.stringValue
                        let isFirstOfDay = when.map { index == 0 || !isSameDay($0, entries[index - 1]) } ?? true
                        let isLastOfDay = when.map {
                            index + 1 == entries.count || !isSameDay($0, entries[index + 1])
                        } ?? true
                        let cause = LogbookCause(
                            entry: event,
                            userNames: userNames,
                            entityName: { entityId in
                                context.states.entity(entityId).map {
                                    context.presenter.name(entityId: entityId, entity: $0)
                                }
                            },
                            domainName: context.presenter.integrationName
                        )
                        HStack(spacing: DesignSystem.Spaces.one) {
                            Circle()
                                .fill(
                                    state.map { HistoryTimelineColor.color(forState: $0, of: entity) }
                                        ?? Color.haDisabled
                                )
                                .frame(width: Self.dotSize, height: Self.dotSize)
                                .frame(width: Self.dotColumnWidth)
                                .frame(maxHeight: .infinity)
                                // The rail that joins a day's entries, in two pieces that stop
                                // short of the dot.
                                .background {
                                    VStack(spacing: Self.railGap * 2) {
                                        Rectangle().fill(isFirstOfDay ? Color.clear : Color.haDivider)
                                        Rectangle().fill(isLastOfDay ? Color.clear : Color.haDivider)
                                    }
                                    .frame(width: Self.railWidth)
                                }
                            Text(
                                state.map { context.presenter.stateName($0, of: entity) }
                                    ?? event["message"]?.stringValue ?? ""
                            )
                            .font(.system(size: 14))
                            .lineLimit(1)
                            Spacer(minLength: DesignSystem.Spaces.one)
                            if let cause {
                                DashboardLogbookCauseBadge(cause: cause)
                            }
                            if let when {
                                Text(context.presenter.timeWithSecondsText(when))
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                            }
                            // `ha-icon-next`: a row leads to what the entry was caused by.
                            MaterialDesignIconsImage(icon: .chevronRightIcon, size: 24)
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                                .accessibilityHidden(true)
                        }
                        .frame(height: Self.rowHeight)
                        // A rule under every entry but the last of its day, from the text on.
                        .overlay(alignment: .bottom) {
                            if !isLastOfDay {
                                Rectangle()
                                    .fill(Color.haDivider)
                                    .frame(height: DesignSystem.Border.Width.default)
                                    .padding(.leading, Self.dotColumnWidth + DesignSystem.Spaces.one)
                            }
                        }
                        .contentShape(Rectangle())
                        // The entry's own dialog has no native version yet, which is said.
                        .onTapGesture { context.perform(.unavailable(.activityEntry)) }
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isButton)
                    }
                }
            }
        } else {
            ProgressView()
                .frame(maxWidth: .infinity)
        }
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = context.presenter.timeZone
        return calendar
    }

    private func isSameDay(_ date: Date, _ other: HADashboardValue) -> Bool {
        other["when"]?.doubleValue.map { calendar.isDate(date, inSameDayAs: Date(timeIntervalSince1970: $0)) } ?? false
    }

    /// `_formatDateHeader`: the date in words, after "Today" or "Yesterday" when it is one.
    private func dayHeader(for date: Date) -> String {
        let fullDate = context.presenter.dateText(date)
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: date),
            to: calendar.startOfDay(for: now)
        ).day ?? 0
        guard days == 0 || days == 1 else { return fullDate }
        let formatter = RelativeDateTimeFormatter()
        formatter.dateTimeStyle = .named
        formatter.locale = context.presenter.language
        let relative = formatter.localizedString(from: DateComponents(day: -days))
        return [relative.leadingCapitalized, fullDate].joined(separator: DashboardEntityPresenter.separator)
    }

    /// How many of the day's entries the details list before leaving the rest to the frontend.
    private static let maximumEntries = 10
    /// The `inline` layout of `ha-logbook-entry`: a 10-point dot in a 28-point column, rows of 40.
    private static let dotSize: CGFloat = 10
    private static let dotColumnWidth: CGFloat = 28
    private static let rowHeight: CGFloat = 40
    /// `.node::before`, `.node::after`: 2 points wide, 9 from the dot's centre.
    private static let railWidth: CGFloat = 2
    private static let railGap: CGFloat = 9
    /// `.date { margin: var(--ha-space-2) 0 0; padding: var(--ha-space-2) ... 0 }`, and a little.
    private static let listTopMargin: CGFloat = 20
    private static let timelineTopMargin: CGFloat = 11
    /// The frontend's chart starts its band a little in from the section's title.
    private static let timelineLeadingMargin: CGFloat = 12
    /// A plot of 162 points over its times, 27 under the section's title.
    private static let chartHeight: CGFloat = 182
    private static let chartTopMargin: CGFloat = 27
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("sensor.living_room_temperature") {
        DashboardMoreInfoHistorySections(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
