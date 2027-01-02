import HADashboardUIKit
import SwiftUI

/// The developer tools' statistics (`tools-statistics`), drawn the way the app's settings are:
/// what the recorder keeps long-term statistics of, the ones with an issue first with what the
/// issue is, searchable.
public struct DashboardStatisticsToolPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[StatisticSummary]>.loading
    @State private var search = ""

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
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
        .navigationTitle(strings.toolsStatistics)
        .navigationBarTitleDisplayMode(.large)
        .task {
            await load()
        }
    }

    private func list(_ statistics: [StatisticSummary]) -> some View {
        let shown = statistics.filter { statistic in
            search.isEmpty || statistic.id.localizedCaseInsensitiveContains(search)
                || name(of: statistic).localizedCaseInsensitiveContains(search)
        }
        return HAInsetList {
            Section {
                if shown.isEmpty {
                    Text(strings.statisticsNone)
                        .haTextStyle(.secondary)
                }
                ForEach(shown) { statistic in
                    row(statistic)
                }
            }
        }
        .searchable(text: $search, prompt: Text(strings.search))
        .refreshable {
            await load()
        }
    }

    private func row(_ statistic: StatisticSummary) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline) {
                Text(name(of: statistic))
                Spacer(minLength: 8)
                if let unit = statistic.unit {
                    Text(unit)
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                }
            }
            Text([statistic.id, statistic.source].compactMap { $0 }.joined(separator: " · "))
                .haFont(.footnote.monospaced())
                .haTextStyle(.secondary)
            ForEach(statistic.issues, id: \.self) { issue in
                Text(strings.statisticsIssues[issue] ?? issue)
                    .haFont(.footnote)
                    .foregroundStyle(Color.haWarningColor)
            }
        }
    }

    /// The statistic by its entity's name, the name the recorder keeps, or its id.
    private func name(of statistic: StatisticSummary) -> String {
        if context.states.entity(statistic.id) != nil {
            return context.entityName(statistic.id)
        }
        return statistic.name ?? statistic.id
    }

    private func load() async {
        async let ids = host.system(.statisticIds)
        async let issues = host.system(.validateStatistics)
        let (idsResult, issuesResult) = await (ids, issues)
        switch idsResult {
        case let .success(value):
            state = .loaded(StatisticSummary.statistics(ids: value, issues: try? issuesResult.get()))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }
}

#Preview {
    let host = DashboardPanelsPreviewHost()
    NavigationStack {
        DashboardStatisticsToolPage(host: host)
    }
    .environmentObject(host.context)
}
