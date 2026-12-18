import HADashboardUI
import Shared
import SwiftUI

/// The activity page, drawn by the app: what happened over a stretch of time, to the sources
/// picked or anywhere in the home when none is. The app's side of the frontend's logbook panel:
/// its toolbar (the sources and the date range), its empty states and its list. It opens on what
/// its address names, as the details' "Show more" does.
struct NativeLogbookPage<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    /// Not observed: a long list redrawn each time a state moves stutters as it scrolls. What the
    /// sources stand for is worked out again once the states are first in.
    private let states: DashboardStateStore
    @State private var hasStates = false
    @State private var target: HistoryTarget
    @State private var interval: DateInterval
    @State private var events: [HADashboardValue]?
    @State private var hasFailed = false
    @State private var isLoading = false
    @State private var now = Date()
    @State private var isShowingSources = false
    @State private var isPickingRange = false
    /// The entry whose details are open.
    @State private var openEntry: DashboardLogbookEntryTarget?
    /// What this page's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()

    private let title: String
    private let barItems: BarItems

    /// - Parameter address: the page's address, whose query names what to show.
    init(
        viewModel: NativeHomeViewModel,
        address: String?,
        title: String,
        @ToolbarContentBuilder barItems: () -> BarItems
    ) {
        let query = HistoryPageAddress(address: address)
        var calendar = Calendar.current
        calendar.timeZone = viewModel.context.presenter.timeZone
        self.viewModel = viewModel
        self.states = viewModel.context.states
        self._hasStates = State(initialValue: !viewModel.context.states.all.isEmpty)
        self._target = State(initialValue: query.target)
        self._interval = State(initialValue: query.interval(now: Date(), calendar: calendar))
        self.title = title
        self.barItems = barItems()
    }

    private var context: DashboardContext {
        viewModel.context
    }

    /// The entities the sources stand for; `nil` for everything that happened.
    private var entityIds: [String]? {
        target.isEmpty ? nil : target.logbookEntityIds(in: context.hass) { states.entity($0) }
    }

    var body: some View {
        let entityIds = entityIds
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
                .modifier(NativeHomeScreenBar(edge: .top) {
                    NativeHistoryToolbar(
                        sourcesLabel: entityIds.map { L10n.NativeHome.History.sourcesCount($0.count) }
                            ?? L10n.NativeHome.History.sources,
                        hasSources: entityIds != nil,
                        interval: $interval,
                        presenter: context.presenter,
                        isLoading: isLoading,
                        onSources: { isShowingSources = true },
                        onPickRange: { isPickingRange = true }
                    )
                })
                .navigationTitle(title)
                .nativeHomeBarStyle(isSolid: true)
                .toolbar {
                    barItems
                    NativeHomeMenuItem(
                        viewModel: viewModel,
                        editTitle: nil,
                        onEdit: {},
                        notificationsSourceID: notificationsSourceID
                    )
                }
                .sheet(isPresented: $isShowingSources) {
                    NativeHistorySourcesSheet(
                        target: $target,
                        context: context,
                        noTargetsText: L10n.NativeHome.Logbook.noTargets,
                        resultCount: entityIds?.count ?? 0
                    )
                    .presentationDetents([.large])
                }
                .sheet(isPresented: $isPickingRange) {
                    NativeDateRangeSheet(interval: $interval, presenter: context.presenter)
                }
                .sheet(item: $openEntry) { entry in
                    DashboardLogbookEntryDetails(entry: entry.entry, now: now)
                        .environmentObject(context)
                }
        }
        .nativeHomeEnvironment(viewModel)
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
                        .font(.system(size: 14))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .padding(DesignSystem.Spaces.two)
                        .frame(maxHeight: .infinity, alignment: .top)
                } else {
                    HAEmptyStateView(
                        icon: .textBoxOutlineIcon,
                        heading: L10n.NativeHome.History.noResultsTitle,
                        description: L10n.NativeHome.Logbook.noResults
                    ) {
                        Button(L10n.NativeHome.History.changeSources) {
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
            HAEmptyStateView(icon: .alertCircleOutlineIcon, description: L10n.NativeHome.Logbook.failed) {}
        } else {
            ProgressView()
        }
    }

    private func load(entityIds: [String]?) async {
        if let entityIds, entityIds.isEmpty {
            events = []
            return
        }
        isLoading = true
        defer { isLoading = false }
        now = Date()
        let loaded = await viewModel.logbook(of: entityIds ?? [], in: interval)
        hasFailed = loaded == nil
        events = loaded
    }
}

#Preview {
    NativeLogbookPage(
        viewModel: NativeHomeViewModel(server: ServerFixture.standard),
        address: "/logbook",
        title: "Activity"
    ) {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    }
}
