import HADashboardUI
import SFSafeSymbols
import SwiftUI

/// The energy dashboard, drawn by the app as the frontend draws it: the views its energy
/// strategy makes of the preferences (Summary, Electricity, Gas, Water) in the view picker a
/// dashboard has, each view's cards in the frontend's order, and the date selection floating at
/// the foot.
///
/// A home with nothing set up gets the frontend's setup wizard there, which has no native
/// version yet: it is said.
public struct DashboardEnergyPage<
    Host: DashboardPanelsHost,
    BarItems: ToolbarContent,
    MenuItems: ToolbarContent
>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host
    @State private var range: EnergyDateRange
    @State private var path: String?
    @State private var data: DashboardEnergyData?
    @State private var hasFailed = false
    @State private var isLoading = false
    @State private var isComparing = false
    @State private var combinesSources = false
    @State private var isPickingRange = false
    @State private var download: DashboardShareItem?

    private let title: String
    private let barItems: BarItems
    private let menuItems: MenuItems

    public init(
        host: Host,
        title: String,
        @ToolbarContentBuilder barItems: () -> BarItems,
        @ToolbarContentBuilder menuItems: () -> MenuItems
    ) {
        self.host = host
        var calendar = Calendar.current
        calendar.timeZone = host.context.presenter.timeZone
        // The frontend opens on today, or on yesterday before 01:00, whose first hour is not in yet.
        self._range = State(initialValue: EnergyRangePreset.today.initialRange(
            now: Date(),
            calendar: calendar,
            midnightRollover: false
        ))
        self.title = title
        self.barItems = barItems()
        self.menuItems = menuItems()
    }

    private var context: DashboardContext {
        host.context
    }

    private var presenter: DashboardEntityPresenter {
        context.presenter
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        return calendar
    }

    private var preferences: EnergyDashboardPreferences {
        host.energyPreferences
    }

    private var views: [EnergyDashboardView] {
        let hass = context.hass
        return EnergyDashboardStrategy.views(preferences: preferences) { entityId in
            let entry = hass.entities[entityId]
            return entry?.areaId ?? entry?.deviceId.flatMap { hass.devices[$0]?.areaId }
        }
    }

    public var body: some View {
        let views = views
        let view = views.first { $0.path.rawValue == path } ?? views.first
        // With several views, the one on screen names the screen, as a dashboard's does.
        let screenTitle = views.count > 1 ? view?.path.title(strings) ?? title : title
        NavigationStack {
            content(view)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
                .modifier(DashboardScreenBar(edge: .bottom) {
                    if let view, view.showsDateSelection {
                        dateSelection(view)
                            .padding(.horizontal, DesignSystem.Spaces.one)
                            .padding(.bottom, DesignSystem.Spaces.one)
                    }
                })
                .navigationTitle(screenTitle)
                // The views are gone between as a dashboard's are, in the picker the Native Home
                // configuration chooses.
                .modifier(host.viewPicker(
                    title: screenTitle,
                    views: views.map { DashboardViewChoice(id: $0.path.rawValue, title: $0.path.title(strings)) },
                    selection: view?.path.rawValue ?? "",
                    onSelect: { path = $0 }
                ))
                .toolbar {
                    barItems
                    menuItems
                }
                .sheet(isPresented: $isPickingRange) {
                    DashboardEnergyRangeSheet(range: $range, presenter: presenter)
                        .presentationDetents([.large])
                }
                .dashboardShareSheet(item: $download)
        }
        .modifier(host.surroundings())
        .task(
            id: "\(range.start.timeIntervalSince1970)|\(range.end.timeIntervalSince1970)|\(isComparing)|\(preferences)"
        ) {
            await load()
        }
    }

    // MARK: - Content

    @ViewBuilder
    private func content(_ view: EnergyDashboardView?) -> some View {
        if EnergyDashboardStrategy.needsSetup(preferences) || view?.path == .setup {
            HAEmptyStateView(icon: .lightningBoltIcon, description: strings.energyNotSetUp)
                .frame(maxHeight: .infinity)
        } else if let view, let data {
            ScrollView {
                VStack(spacing: DesignSystem.Spaces.one) {
                    ForEach(Array(Self.rows(of: view.cardsInOneColumn).enumerated()), id: \.offset) { _, row in
                        // Gauges two to a row, as on a phone (`grid_options.columns: 6`).
                        HStack(alignment: .top, spacing: DesignSystem.Spaces.one) {
                            ForEach(Array(row.enumerated()), id: \.offset) { _, card in
                                cardView(card, view: view, data: data)
                                    .frame(maxWidth: .infinity)
                            }
                            if row.count == 1, case .gauge = row[0] {
                                Color.clear.frame(maxWidth: .infinity)
                            }
                        }
                    }
                }
                .padding(DesignSystem.Spaces.one)
            }
            .refreshable {
                await load()
            }
            // Each view opens at its top.
            .id(view.path)
        } else if hasFailed {
            HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.energyFailed)
                .frame(maxHeight: .infinity)
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func cardView(_ card: EnergyCard, view: EnergyDashboardView, data: DashboardEnergyData) -> some View {
        DashboardEnergyCardView(
            card: card,
            preferences: preferences,
            data: data,
            range: range,
            period: range.suggestedPeriod(calendar: calendar),
            combineFlag: view.showsCombineSourcesToggle ? combinesSources : nil,
            isComparing: isComparing,
            currency: host.currency
        )
    }

    /// The cards a row at a time: two gauges side by side, any other card alone.
    private static func rows(of cards: [EnergyCard]) -> [[EnergyCard]] {
        var rows: [[EnergyCard]] = []
        for card in cards {
            if case .gauge = card, let last = rows.last, last.count == 1, case .gauge = last[0] {
                rows[rows.count - 1].append(card)
            } else {
                rows.append([card])
            }
        }
        return rows
    }

    // MARK: - Date selection

    private func dateSelection(_ view: EnergyDashboardView) -> some View {
        let years = range.subtitleYears(calendar: calendar)
        return HAEnergyDateSelection(
            title: rangeTitle,
            subtitle: years.map { years in years.end.map { "\(years.start)–\($0)" } ?? "\(years.start)" },
            labels: HAEnergyDateSelectionLabels(
                selectPeriod: strings.energyDateSelectPeriod,
                now: strings.energyDateNow,
                previous: strings.energyDatePrevious,
                next: strings.energyDateNext,
                moreOptions: strings.energyDateMoreOptions,
                compare: strings.energyDateCompare,
                combineSources: strings.energyDateCombineSources,
                downloadData: strings.energyDateDownloadData
            ),
            isLoading: isLoading,
            isComparing: isComparing,
            isCombiningSources: view.showsCombineSourcesToggle && preferences.hasCombinableSources()
                ? combinesSources : nil,
            onPickPeriod: { isPickingRange = true },
            onNow: { range = range.containingNow(calendar: calendar) },
            onPrevious: { range = range.shifted(forward: false, calendar: calendar) },
            onNext: { range = range.shifted(forward: true, calendar: calendar) },
            onToggleCompare: { isComparing.toggle() },
            onToggleCombineSources: { combinesSources.toggle() },
            onDownload: downloadData,
            // Floating over the content as an iOS toolbar does, not on the frontend's card.
            background: .glass
        )
    }

    /// The period selector's title (`_simpleRange`): "Thu, Dec 18", "December", "Oct–Dec", "2026",
    /// "Dec 11–Dec 18".
    private var rangeTitle: String {
        func format(_ date: Date, _ template: String) -> String {
            let formatter = DateFormatter()
            formatter.locale = presenter.language
            formatter.timeZone = presenter.timeZone
            formatter.setLocalizedDateFormatFromTemplate(template)
            return formatter.string(from: date)
        }
        switch range.kind(calendar: calendar) {
        case .day: return format(range.start, "EEEMMMd")
        case .month: return format(range.start, "MMMM")
        case .year: return format(range.start, "y")
        case .quarter, .twelveMonths, .months: return "\(format(range.start, "MMM"))–\(format(range.end, "MMM"))"
        case .other: return "\(format(range.start, "MMMd"))–\(format(range.end, "MMMd"))"
        }
    }

    // MARK: - Reading

    private func load() async {
        guard !EnergyDashboardStrategy.needsSetup(preferences) else {
            return
        }
        isLoading = true
        defer { isLoading = false }
        let info = await host.energyInfo()
        let statistics = preferences.referencedStatistics(info: info)
        let period = range.suggestedPeriod(calendar: calendar)
        async let changes = host.energyChanges(of: statistics, in: range, period: period)
        async let metadata = host.statisticsMetadata(of: statistics)
        var compareChanges: EnergyChanges?
        if isComparing {
            compareChanges = await host.energyChanges(
                of: statistics,
                in: range.compareRange(.previous, calendar: calendar),
                period: period
            )
        }
        guard let loaded = await changes else {
            hasFailed = data == nil
            return
        }
        data = await DashboardEnergyData(
            changes: loaded,
            compareChanges: compareChanges,
            metadata: metadata,
            info: info
        )
        hasFailed = false
    }

    /// `downloadEnergyData`: a row per statistic with its change at each time, as `energy.csv`.
    private func downloadData() {
        guard let data else {
            return
        }
        let starts = data.changes.starts
        let formatter = ISO8601DateFormatter()
        var lines = ["entity_id,type,unit," + starts.map { formatter.string(from: $0) }.joined(separator: ",")]
        for (statistic, changes) in data.changes.byStatistic.sorted(by: { $0.key < $1.key }) {
            let byStart = Dictionary(changes.map { ($0.start, $0.value) }, uniquingKeysWith: { first, _ in first })
            let unit = data.metadata[statistic]?.unit ?? ""
            lines
                .append(
                    "\(statistic),,\(unit)," + starts.map { byStart[$0].map { String($0) } ?? "" }
                        .joined(separator: ",")
                )
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("energy.csv")
        guard (try? lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)) != nil else {
            return
        }
        download = DashboardShareItem(items: [url])
    }
}

#Preview {
    DashboardEnergyPage(host: DashboardPanelsPreviewHost(), title: "Energy") {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    } menuItems: {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .ellipsis)
        }
    }
}
