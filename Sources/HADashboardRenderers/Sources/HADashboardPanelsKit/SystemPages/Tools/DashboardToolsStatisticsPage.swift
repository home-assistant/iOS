import HADashboardUIKit
import SwiftUI

/// The developer tools' statistics (`tools-statistics`), drawn the way the app's settings are:
/// what the recorder keeps long-term statistics of, the ones with an issue first with what the
/// issue is, narrowed by the search. A statistic's menu fixes its issue (or explains it), deletes
/// its statistics in a time range, adjusts its sum when it has one, and opens its entity's
/// details. Selecting statistics deletes them all at once, after asking as the frontend asks.
public struct DashboardToolsStatisticsPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[ToolsStatistic]>.loading
    @State private var search: String
    @State private var editMode = EditMode.inactive
    @State private var selection: Set<String> = []
    @State private var isAskingToDeleteSelected = false
    @State private var sheet: Sheet?
    @State private var failure: String?

    /// What a statistic's menu opens.
    private enum Sheet: Identifiable {
        case fix(StatisticIssue)
        case adjust(ToolsStatistic)
        case clearRange(ToolsStatistic)

        var id: String {
            switch self {
            case let .fix(issue): "fix-\(issue.statisticId)-\(issue.rawType)"
            case let .adjust(statistic): "adjust-\(statistic.id)"
            case let .clearRange(statistic): "clear-\(statistic.id)"
            }
        }
    }

    public init(host: Host, query: SystemPagesQuery = SystemPagesQuery()) {
        self.host = host
        self._search = State(initialValue: query["search"] ?? "")
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(statistics):
                list(statistics)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.statisticsTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                selectionMenu
            }
        }
        .environment(\.editMode, $editMode)
        .sheet(item: $sheet) { sheet in
            NavigationStack {
                switch sheet {
                case let .fix(issue):
                    if issue.type == .unitsChanged {
                        DashboardStatisticsFixUnitsView(host: host, issue: issue, name: name(of: issue.statisticId)) {
                            Task { await load() }
                        }
                    } else {
                        DashboardStatisticsFixView(host: host, issue: issue, name: name(of: issue.statisticId)) {
                            Task { await load() }
                        }
                    }
                case let .adjust(statistic):
                    DashboardStatisticsAdjustSumView(host: host, statistic: statistic)
                case let .clearRange(statistic):
                    DashboardStatisticsClearRangeView(host: host, statistic: statistic, name: name(of: statistic))
                }
            }
            .modifier(host.surroundings())
        }
        .systemPagesFailureAlert($failure)
        .task {
            await load()
        }
    }

    /// The bar's menu: into and out of selecting, and what selecting offers.
    private var selectionMenu: some View {
        Menu {
            if editMode.isEditing {
                Button(strings.statisticsSelectAll) {
                    selection = Set(shown(state.value ?? []).map(\.id))
                }
                Button(strings.statisticsSelectAllIssues) {
                    selection = Set(shown(state.value ?? []).filter { !$0.issues.isEmpty }.map(\.id))
                }
                Button(strings.statisticsSelectNone) {
                    selection = []
                }
                Button(strings.statisticsDeleteSelected, role: .destructive) {
                    isAskingToDeleteSelected = true
                }
                .disabled(selection.isEmpty)
                Button(strings.statisticsExitSelection) {
                    selection = []
                    editMode = .inactive
                }
            } else {
                Button(strings.statisticsEnterSelection) {
                    editMode = .active
                }
            }
        } label: {
            Label(strings.menu, systemSymbol: editMode.isEditing ? .checkmarkCircleFill : .checkmarkCircle)
        }
        .confirmationDialog(
            strings.statisticsMultiDeleteTitle,
            isPresented: $isAskingToDeleteSelected,
            titleVisibility: .visible
        ) {
            Button(strings.delete, role: .destructive) {
                Task {
                    await deleteSelected()
                }
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        } message: {
            Text(strings.statisticsMultiDeleteText(selection.count))
        }
    }

    private func shown(_ statistics: [ToolsStatistic]) -> [ToolsStatistic] {
        let search = search.trimmingCharacters(in: .whitespaces)
        guard !search.isEmpty else {
            return statistics
        }
        return statistics.filter { statistic in
            [statistic.id, name(of: statistic), statistic.source, statistic.unit ?? ""]
                .contains { $0.localizedCaseInsensitiveContains(search) }
                || statistic.issues.contains { strings.issue($0).localizedCaseInsensitiveContains(search) }
        }
    }

    private func list(_ statistics: [ToolsStatistic]) -> some View {
        let shown = shown(statistics)
        return HAInsetList(selection: $selection) {
            Section {
                if shown.isEmpty {
                    Text(strings.statisticsNone)
                        .haTextStyle(.secondary)
                }
                ForEach(shown) { statistic in
                    row(statistic)
                        .tag(statistic.id)
                }
            }
        }
        .searchable(text: $search, prompt: Text(strings.search))
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .refreshable {
            await load()
        }
    }

    private func row(_ statistic: ToolsStatistic) -> some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline) {
                    Text(name(of: statistic))
                    Spacer(minLength: 8)
                    if let unit = statistic.unit, !unit.isEmpty {
                        Text(unit)
                            .haFont(.subheadline)
                            .haTextStyle(.secondary)
                    }
                }
                Text([statistic.id, statistic.source].filter { !$0.isEmpty }.joined(separator: " · "))
                    .haFont(.footnote.monospaced())
                    .haTextStyle(.secondary)
                if statistic.issues.isEmpty {
                    Text(strings.statisticsNoIssue)
                        .haFont(.footnote)
                        .haTextStyle(.tertiary)
                }
                ForEach(Array(statistic.issues.enumerated()), id: \.offset) { _, issue in
                    Text(strings.issue(issue))
                        .haFont(.footnote)
                        .foregroundStyle(Color.haWarningColor)
                }
            }
            if !editMode.isEditing {
                menu(statistic)
            }
        }
    }

    /// What the table offers at the end of a statistic's row.
    private func menu(_ statistic: ToolsStatistic) -> some View {
        Menu {
            if let issue = statistic.issueToFix {
                Button {
                    sheet = .fix(issue)
                } label: {
                    Label(
                        statistic.hasFixableIssue ? strings.statisticsFix : strings.statisticsInfo,
                        systemSymbol: statistic.hasFixableIssue ? .wrenchAndScrewdriver : .infoCircle
                    )
                }
            }
            Button {
                sheet = .clearRange(statistic)
            } label: {
                Label(strings.statisticsClearRangeTitle, systemSymbol: .clockBadgeXmark)
            }
            if statistic.hasSum {
                Button {
                    sheet = .adjust(statistic)
                } label: {
                    Label(strings.statisticsAdjustSum, systemSymbol: .plusminus)
                }
            }
            if host.context.states.entity(statistic.id) != nil {
                Button {
                    host.context.perform(.moreInfo(entityId: statistic.id))
                } label: {
                    Label(strings.statesMoreInfo, systemSymbol: .infoCircle)
                }
            }
        } label: {
            Image(systemSymbol: .ellipsisCircle)
                .font(.title3)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
                .accessibilityLabel(strings.menu)
        }
    }

    /// A statistic by its entity's name, the name the recorder keeps, or its id
    /// (`getStatisticLabel`).
    private func name(of statistic: ToolsStatistic) -> String {
        if host.context.states.entity(statistic.id) != nil {
            return host.context.entityName(statistic.id)
        }
        return statistic.name ?? statistic.id
    }

    private func name(of statisticId: String) -> String {
        if let statistic = state.value?.first(where: { $0.id == statisticId }) {
            return name(of: statistic)
        }
        return statisticId
    }

    /// The statistics and what is wrong with them, read together; the recorder is then told to
    /// bring its repairs about them up to date, as the frontend tells it.
    private func load() async {
        async let ids = host.systemPages(.statisticIds)
        async let issues = host.systemPages(.validateStatistics)
        let (idsResult, issuesResult) = await (ids, issues)
        switch idsResult {
        case let .success(value):
            state = .loaded(ToolsStatistic.statistics(ids: value, issues: try? issuesResult.get()))
            _ = await host.systemPages(.updateStatisticsIssues)
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }

    /// `recorder/clear_statistics` with every selected statistic, then the list again.
    private func deleteSelected() async {
        let ids = selection.sorted()
        guard !ids.isEmpty else {
            return
        }
        if case let .failure(error) = await host.systemPages(.clearStatistics(statisticIds: ids, range: nil)) {
            failure = error.message ?? strings.statisticsClearingFailed
        }
        selection = []
        editMode = .inactive
        await load()
    }
}

#Preview {
    NavigationStack {
        DashboardToolsStatisticsPage(host: DashboardSystemPagesPreviewHost())
    }
}
