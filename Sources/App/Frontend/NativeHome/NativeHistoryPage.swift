import HADashboardUI
import Shared
import SwiftUI

/// The history page, drawn by the app: what the sources picked read and went through over a
/// stretch of time. The app's side of the frontend's history panel: its toolbar (the sources and
/// the date range), its empty states, and its charts (a timeline, then a line chart per unit).
/// It opens on what its address names, as the details' "Show more" does.
struct NativeHistoryPage<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    /// Not observed: a long list redrawn each time a state moves stutters as it scrolls. What the
    /// sources stand for is worked out again once the states are first in.
    private let states: DashboardStateStore
    @State private var hasStates = false
    @State private var target: HistoryTarget
    @State private var interval: DateInterval
    @State private var history: [String: [DashboardHistoryPoint]]?
    @State private var hasFailed = false
    @State private var isLoading = false
    /// When what is shown was read: where a stretch that runs into the future stops.
    @State private var now = Date()
    @State private var isShowingSources = false
    @State private var isPickingRange = false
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
        // Without sources in its address, the page opens on the ones it last showed.
        self._target = State(
            initialValue: query.target.isEmpty ? viewModel.lastHistoryTarget ?? query.target : query.target
        )
        self._interval = State(initialValue: query.interval(now: Date(), calendar: calendar))
        self.title = title
        self.barItems = barItems()
    }

    private var context: DashboardContext {
        viewModel.context
    }

    /// The entities the sources stand for.
    private var entityIds: [String] {
        target.resolvedEntityIds(in: context.hass) { states.entity($0) != nil }
    }

    private var sourcesLabel: String {
        target.isEmpty ? L10n.NativeHome.History.sources : L10n.NativeHome.History.sourcesCount(entityIds.count)
    }

    var body: some View {
        let entityIds = entityIds
        NavigationStack {
            content(entityIds: entityIds)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
                .modifier(NativeHomeScreenBar(edge: .top) {
                    NativeHistoryToolbar(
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
                        noTargetsText: L10n.NativeHome.History.noTargets,
                        resultCount: entityIds.count
                    )
                    .presentationDetents([.large])
                }
                .sheet(isPresented: $isPickingRange) {
                    NativeDateRangeSheet(interval: $interval, presenter: context.presenter)
                }
        }
        .nativeHomeEnvironment(viewModel)
        .onReceive(states.$revision) { _ in
            if !hasStates, !states.all.isEmpty {
                hasStates = true
            }
        }
        .onAppear {
            viewModel.lastHistoryTarget = target
        }
        .onChange(of: target) { target in
            viewModel.lastHistoryTarget = target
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
                heading: L10n.NativeHome.History.startSearchTitle,
                description: L10n.NativeHome.History.startSearch
            ) {
                changeSourcesButton
            }
        } else if let history {
            if entityIds.isEmpty || history.values.allSatisfy(\.isEmpty) {
                HAEmptyStateView(
                    icon: .chartBoxOutlineIcon,
                    heading: L10n.NativeHome.History.noResultsTitle,
                    description: L10n.NativeHome.History.noResults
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
            HAEmptyStateView(icon: .alertCircleOutlineIcon, description: L10n.NativeHome.History.failed) {}
        } else {
            ProgressView()
        }
    }

    private var changeSourcesButton: some View {
        Button(L10n.NativeHome.History.changeSources) {
            isShowingSources = true
        }
        .buttonStyle(.linkButton)
    }

    private func load(entityIds: [String]) async {
        guard !entityIds.isEmpty else {
            history = [:]
            return
        }
        isLoading = true
        defer { isLoading = false }
        now = Date()
        let loaded = await viewModel.history(of: entityIds, in: interval)
        hasFailed = loaded == nil
        history = loaded
    }
}

#Preview {
    NativeHistoryPage(
        viewModel: NativeHomeViewModel(server: ServerFixture.standard),
        address: "/history?entity_id=light.kitchen",
        title: "History"
    ) {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    }
}
