import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The history page, drawn by the app: what the sources picked read and went through over a
/// stretch of time. The app's side of the frontend's history panel: its toolbar (the sources and
/// the date range), its empty states, and its charts (a timeline, then a line chart per unit).
/// It opens on what its address names, as the details' "Show more" does.
public struct DashboardHistoryPage<
    Host: DashboardPanelsHost,
    BarItems: ToolbarContent,
    MenuItems: ToolbarContent
>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host
    /// Not observed: a long list redrawn each time a state moves stutters as it scrolls. What the
    /// sources stand for is worked out again once the states are first in.
    private let states: DashboardStateStore
    @State private var hasStates = false
    @State private var target: HistoryTarget
    @State private var interval: DateInterval
    @State private var history: [String: [DashboardHistoryPoint]]?
    @State private var hasFailed = false
    @State private var isLoading = false
    /// How many times the page was read.
    @State private var loads = 0
    /// When what is shown was read: where a stretch that runs into the future stops.
    @State private var now = Date()
    @State private var isShowingSources = false
    @State private var isPickingRange = false

    private let title: String
    private let barItems: BarItems
    private let menuItems: MenuItems

    /// - Parameter address: the page's address, whose query names what to show.
    public init(
        host: Host,
        address: String?,
        title: String,
        @ToolbarContentBuilder barItems: () -> BarItems,
        @ToolbarContentBuilder menuItems: () -> MenuItems
    ) {
        let query = HistoryPageAddress(address: address)
        var calendar = Calendar.current
        calendar.timeZone = host.context.presenter.timeZone
        self.host = host
        self.states = host.context.states
        self._hasStates = State(initialValue: !host.context.states.all.isEmpty)
        // Without sources in its address, the page opens on the ones it last showed.
        self._target = State(
            initialValue: query.target.isEmpty ? host.lastHistoryTarget ?? query.target : query.target
        )
        self._interval = State(initialValue: query.interval(now: Date(), calendar: calendar))
        self.title = title
        self.barItems = barItems()
        self.menuItems = menuItems()
    }

    private var context: DashboardContext {
        host.context
    }

    /// The entities the sources stand for.
    private var entityIds: [String] {
        target.resolvedEntityIds(in: context.hass) { states.entity($0) != nil }
    }

    private var sourcesLabel: String {
        target.isEmpty ? strings.historySources : strings.historySourcesCount(entityIds.count)
    }

    public var body: some View {
        let entityIds = entityIds
        NavigationStack {
            content(entityIds: entityIds)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .haThemedText()
                .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
                .haThemedNavigationTitle()
                .modifier(DashboardScreenBar(edge: .top) {
                    DashboardHistoryToolbar(
                        sourcesLabel: sourcesLabel,
                        hasSources: !target.isEmpty,
                        interval: $interval,
                        presenter: context.presenter,
                        isLoading: isLoading,
                        onSources: { isShowingSources = true },
                        onPickRange: { isPickingRange = true }
                    )
                })
                .navigationTitle(title)
                .dashboardBarStyle()
                .toolbar {
                    barItems
                    menuItems
                }
                .sheet(isPresented: $isShowingSources) {
                    DashboardHistorySourcesSheet(
                        target: $target,
                        context: context,
                        noTargetsText: strings.historyNoTargets,
                        resultCount: entityIds.count
                    )
                    .presentationDetents([.large])
                }
                .sheet(isPresented: $isPickingRange) {
                    DashboardDateRangeSheet(interval: $interval, presenter: context.presenter)
                }
        }
        .modifier(host.surroundings())
        .onReceive(states.$revision) { _ in
            if !hasStates, !states.all.isEmpty {
                hasStates = true
            }
        }
        .onAppear {
            host.lastHistoryTarget = target
        }
        .onChange(of: target) { target in
            host.lastHistoryTarget = target
        }
        // While the sources are being picked nothing is read: it is, once they are closed.
        .task(
            id: isShowingSources ? nil :
                // Asked again once the states are in, for what the sources stand for.
                "\(hasStates)|\(entityIds)|\(interval.start.timeIntervalSince1970)|\(interval.end.timeIntervalSince1970)"
        ) {
            guard !isShowingSources else {
                return
            }
            await load(entityIds: entityIds)
        }
    }

    @ViewBuilder
    private func content(entityIds: [String]) -> some View {
        if target.isEmpty {
            HAEmptyStateView(
                icon: .chartBoxOutlineIcon,
                heading: strings.historyStartSearchTitle,
                description: strings.historyStartSearch
            ) {
                changeSourcesButton
            }
        } else if let history {
            if entityIds.isEmpty || history.values.allSatisfy(\.isEmpty) {
                HAEmptyStateView(
                    icon: .chartBoxOutlineIcon,
                    heading: strings.historyNoResultsTitle,
                    description: strings.historyNoResults
                ) {
                    changeSourcesButton
                }
            } else {
                ScrollView {
                    DashboardHistoryCharts(entityIds: entityIds, history: history, interval: interval, now: now)
                        .padding(.horizontal, DesignSystem.Spaces.one)
                        .padding(.vertical, DesignSystem.Spaces.two)
                }
                .refreshable {
                    await load(entityIds: entityIds)
                }
            }
        } else if hasFailed {
            HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.historyFailed) {}
        } else {
            ProgressView()
        }
    }

    private var changeSourcesButton: some View {
        Button(strings.historyChangeSources) {
            isShowingSources = true
        }
        .buttonStyle(.linkButton)
    }

    private func load(entityIds: [String]) async {
        guard !entityIds.isEmpty else {
            loads += 1
            isLoading = false
            history = [:]
            return
        }
        loads += 1
        let load = loads
        isLoading = true
        now = Date()
        let loaded = await host.history(of: entityIds, in: interval)
        // Something else was asked for meanwhile, and is being read.
        guard load == loads else {
            return
        }
        isLoading = false
        hasFailed = loaded == nil
        history = loaded
    }
}

#Preview {
    DashboardHistoryPage(
        host: DashboardPanelsPreviewHost(),
        address: "/history?entity_id=light.kitchen",
        title: "History"
    ) {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    } menuItems: {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .ellipsis)
        }
    }
}
