import HADashboardUIKit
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
    /// How many times the page was read.
    @State private var loads = 0
    @State private var isComparing = false
    @State private var combinesSources = false
    @State private var isPickingRange = false
    @State private var download: DashboardShareItem?
    @State private var hiddenCards = EnergyHiddenCards()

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
        return EnergyDashboardStrategy.views(preferences: preferences, hiddenCards: hiddenCards.keys) { entityId in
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
                .haThemedText()
                .dashboardPageBackground(context: context)
                .haThemedNavigationTitle()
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
        // Read each time the page appears: the cards are hidden from the energy settings.
        .task {
            await loadHiddenCards()
        }
    }

    // MARK: - Content

    @ViewBuilder
    private func content(_ view: EnergyDashboardView?) -> some View {
        if EnergyDashboardStrategy.needsSetup(preferences) || view?.path == .setup {
            HAEmptyStateView(icon: .lightningBoltIcon, description: strings.energyNotSetUp)
                .frame(maxHeight: .infinity)
        } else if let view, let data {
            // Without a bar, as every dashboard.
            ScrollView(showsIndicators: false) {
                VStack(spacing: DesignSystem.Spaces.one) {
                    if !view.badges.isEmpty {
                        DashboardEnergyBadges(states: context.states, badges: view.badges, preferences: preferences)
                            .padding(.vertical, DesignSystem.Spaces.one)
                    }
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
                .haPageBackgroundContent()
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
            // Without a date selection a view is of today, whatever the others show.
            range: view.showsDateSelection ? range : EnergyRangePreset.today.range(now: Date(), calendar: calendar),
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

    private var rangeTitle: String {
        range.title(presenter: presenter, calendar: calendar)
    }

    // MARK: - Reading

    private func load() async {
        guard !EnergyDashboardStrategy.needsSetup(preferences) else {
            return
        }
        loads += 1
        let load = loads
        isLoading = true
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
        let (loaded, loadedMetadata) = await (changes, metadata)
        // Another period was asked for meanwhile, and is being read.
        guard load == loads else {
            return
        }
        isLoading = false
        guard let loaded else {
            hasFailed = data == nil
            return
        }
        data = DashboardEnergyData(
            changes: loaded,
            compareChanges: compareChanges,
            metadata: loadedMetadata,
            info: info
        )
        hasFailed = false
    }

    /// The cards hidden for everyone. A server that says nothing of them leaves them as they were.
    private func loadHiddenCards() async {
        if case let .success(answer)? = await (host as? any DashboardDashboardsHost)?.dashboards(.systemData(.energy)) {
            hiddenCards = EnergyHiddenCards(systemData: answer["value"])
        }
    }

    private func downloadData() {
        if let url = data?.downloadFile() {
            download = DashboardShareItem(items: [url])
        }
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
