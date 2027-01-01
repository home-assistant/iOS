import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The activity page, drawn by the app: what happened over a stretch of time, to the sources
/// picked or anywhere in the home when none is. The app's side of the frontend's logbook panel:
/// its toolbar (the sources and the date range), its empty states and its list. It opens on what
/// its address names, as the details' "Show more" does.
public struct DashboardLogbookPage<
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
    @State private var events: [HADashboardValue]?
    @State private var hasFailed = false
    @State private var isLoading = false
    /// How many times the page was read.
    @State private var loads = 0
    @State private var now = Date()
    @State private var isShowingSources = false
    @State private var isPickingRange = false
    /// The entry whose details are open.
    @State private var openEntry: DashboardLogbookEntryTarget?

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
        self._target = State(initialValue: query.target)
        self._interval = State(initialValue: query.interval(now: Date(), calendar: calendar))
        self.title = title
        self.barItems = barItems()
        self.menuItems = menuItems()
    }

    private var context: DashboardContext {
        host.context
    }

    /// The entities the sources stand for; `nil` for everything that happened.
    private var entityIds: [String]? {
        target.isEmpty ? nil : target.logbookEntityIds(in: context.hass) { states.entity($0) }
    }

    public var body: some View {
        let entityIds = entityIds
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .haThemedText()
                .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
                .haThemedNavigationTitle()
                .modifier(DashboardScreenBar(edge: .top) {
                    DashboardHistoryToolbar(
                        sourcesLabel: entityIds.map { strings.historySourcesCount($0.count) }
                            ?? strings.historySources,
                        hasSources: entityIds != nil,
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
                        noTargetsText: strings.logbookNoTargets,
                        resultCount: entityIds?.count ?? 0
                    )
                    .presentationDetents([.large])
                }
                .sheet(isPresented: $isPickingRange) {
                    DashboardDateRangeSheet(interval: $interval, presenter: context.presenter)
                }
                // A row has a chevron, so it pushes its details onto the page's stack rather than
                // opening a sheet over it, as the details dialog's rows do.
                .navigationDestination(isPresented: Binding(
                    get: { openEntry != nil },
                    set: {
                        if !$0 {
                            openEntry = nil
                        }
                    }
                )) {
                    if let entry = openEntry {
                        DashboardLogbookEntryDetails(entry: entry.entry, now: now, isPushed: true)
                            .haThemedText()
                            .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
                            .haThemedNavigationTitle()
                            .environmentObject(context)
                    }
                }
        }
        .modifier(host.surroundings())
        .onReceive(states.$revision) { _ in
            if !hasStates, !states.all.isEmpty {
                hasStates = true
            }
        }
        .task(
            id: isShowingSources ? nil :
                // Asked again once the states are in, for what the sources stand for.
                "\(hasStates)|\(entityIds ?? [])|\(interval.start.timeIntervalSince1970)|\(interval.end.timeIntervalSince1970)"
        ) {
            guard !isShowingSources else {
                return
            }
            await load(entityIds: entityIds)
        }
    }

    @ViewBuilder
    private var content: some View {
        if let events {
            if events.isEmpty {
                if target.isEmpty {
                    Text(context.strings.logbookEmpty)
                        .haFont(.system(size: 14))
                        .haTextStyle(.secondary)
                        .padding(DesignSystem.Spaces.two)
                        .frame(maxHeight: .infinity, alignment: .top)
                } else {
                    HAEmptyStateView(
                        icon: .textBoxOutlineIcon,
                        heading: strings.historyNoResultsTitle,
                        description: strings.logbookNoResults
                    ) {
                        Button(strings.historyChangeSources) {
                            isShowingSources = true
                        }
                        .buttonStyle(.linkButton)
                    }
                }
            } else {
                ScrollView {
                    DashboardLogbookDays(events: events, now: now) { entry in
                        openEntry = DashboardLogbookEntryTarget(entry: entry)
                    }
                    .padding(.bottom, DesignSystem.Spaces.two)
                }
                .refreshable {
                    await load(entityIds: entityIds)
                }
            }
        } else if hasFailed {
            HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.logbookFailed) {}
        } else {
            ProgressView()
        }
    }

    private func load(entityIds: [String]?) async {
        if let entityIds, entityIds.isEmpty {
            loads += 1
            isLoading = false
            events = []
            return
        }
        loads += 1
        let load = loads
        isLoading = true
        now = Date()
        let loaded = await host.logbook(of: entityIds ?? [], in: interval)
        // Something else was asked for meanwhile, and is being read.
        guard load == loads else {
            return
        }
        isLoading = false
        hasFailed = loaded == nil
        events = loaded
    }
}

#Preview {
    DashboardLogbookPage(
        host: DashboardPanelsPreviewHost(),
        address: "/logbook",
        title: "Activity"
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
