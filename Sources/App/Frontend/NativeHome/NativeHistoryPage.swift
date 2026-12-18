import HADashboardUI
import Shared
import SwiftUI

/// The history page, drawn by the app: what the entities picked read and went through over a
/// stretch of time, as charts. The app's side of the frontend's history panel, which opens on
/// the entities and the stretch its address names, as the details' "Show more" does.
struct NativeHistoryPage<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    @State private var entityIds: [String]
    @State private var interval: DateInterval
    @State private var history: [String: [DashboardHistoryPoint]]?
    @State private var hasFailed = false
    /// When what is shown was read: where a stretch that runs into the future stops.
    @State private var now = Date()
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
        self._entityIds = State(initialValue: query.entityIds)
        self._interval = State(initialValue: query.interval(now: Date(), calendar: calendar))
        self.title = title
        self.barItems = barItems()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DesignSystem.Spaces.two) {
                    NativeHistoryFilters(entityIds: $entityIds, interval: $interval, context: viewModel.context)
                    if entityIds.isEmpty {
                        HAEmptyStateView(icon: .chartLineIcon, description: L10n.NativeHome.History.chooseEntities)
                    } else if let history {
                        DashboardHistoryCharts(entityIds: entityIds, history: history, interval: interval, now: now)
                    } else if hasFailed {
                        HAEmptyStateView(icon: .alertCircleOutlineIcon, description: L10n.NativeHome.History.failed)
                    } else {
                        ProgressView()
                            .padding(DesignSystem.Spaces.four)
                    }
                }
                .padding(DesignSystem.Spaces.two)
            }
            .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
            .refreshable {
                await load()
            }
            .navigationTitle(title)
            .nativeHomeBarStyle()
            .toolbar {
                barItems
                NativeHomeMenuItem(
                    viewModel: viewModel,
                    editTitle: nil,
                    onEdit: {},
                    notificationsSourceID: notificationsSourceID
                )
            }
        }
        .nativeHomeEnvironment(viewModel)
        .task(id: "\(entityIds)|\(interval.start.timeIntervalSince1970)|\(interval.end.timeIntervalSince1970)") {
            await load()
        }
    }

    private func load() async {
        guard !entityIds.isEmpty else {
            history = [:]
            return
        }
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
