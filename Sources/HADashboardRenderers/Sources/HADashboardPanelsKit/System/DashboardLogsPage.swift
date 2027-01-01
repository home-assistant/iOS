import HADashboardUIKit
import SwiftUI

/// The logs page of Home Assistant's settings (`ha-config-logs` with its `system-log-card`), drawn
/// the way the app's settings are: what the integrations logged at warning or above, newest first,
/// searchable and narrowed by level. An entry pushes its details; the bar's menu clears the log.
public struct DashboardLogsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardPanelNow) private var now
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[SystemLogEntry]>.loading
    @State private var search = ""
    /// The levels shown; all of them when empty, as the frontend's filter is.
    @State private var levels: Set<SystemLogLevel> = []

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(entries):
                list(entries)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.logsTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Section(strings.logsLevelFilter) {
                        ForEach(SystemLogLevel.filterable, id: \.self) { level in
                            // A button with a tick rather than a toggle: a toggle in a bar's menu
                            // here does not take a tap.
                            Button {
                                if levels.contains(level) {
                                    levels.remove(level)
                                } else {
                                    levels.insert(level)
                                }
                            } label: {
                                if levels.contains(level) {
                                    Label(level.title(strings), systemSymbol: .checkmark)
                                } else {
                                    Text(level.title(strings))
                                }
                            }
                        }
                    }
                    Button {
                        Task {
                            await load()
                        }
                    } label: {
                        Label(strings.refresh, systemSymbol: .arrowClockwise)
                    }
                    Button(role: .destructive) {
                        Task {
                            await clear()
                        }
                    } label: {
                        Label(strings.logsClear, systemSymbol: .trash)
                    }
                } label: {
                    Label(strings.logsTitle, systemSymbol: .ellipsis)
                }
            }
        }
        .task {
            await load()
        }
    }

    private func list(_ entries: [SystemLogEntry]) -> some View {
        let shown = entries.filter { entry in
            (levels.isEmpty || levels.contains(entry.level)) && entry.matches(search: search)
        }
        let timeFormat = DashboardLogTimeFormat(presenter: host.context.presenter, now: now ?? Date())
        return HAInsetList {
            Section {
                NavigationLink(strings.logsShowRaw) {
                    DashboardRawLogView(host: host)
                        .modifier(host.surroundings())
                }
            }
            Section {
                if shown.isEmpty {
                    Text(strings.logsNoIssues)
                        .haTextStyle(.secondary)
                }
                ForEach(shown) { entry in
                    NavigationLink {
                        DashboardLogEntryView(entry: entry)
                            .modifier(host.surroundings())
                    } label: {
                        DashboardLogEntryRow(entry: entry, timeFormat: timeFormat)
                    }
                }
            }
        }
        .searchable(text: $search, prompt: Text(strings.logsSearch))
        .refreshable {
            await load()
        }
    }

    private func load() async {
        switch await host.system(.systemLog) {
        case let .success(value):
            // Newest first, as the frontend sorts them.
            state = .loaded(SystemLogEntry.entries(in: value).sorted { $0.timestamp > $1.timestamp })
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }

    /// `system_log.clear`, then the log again.
    private func clear() async {
        host.context.perform(.performAction(HADashboardServiceCall(domain: "system_log", service: "clear")))
        state = .loaded([])
    }
}

#Preview {
    NavigationStack {
        DashboardLogsPage(host: DashboardPanelsPreviewHost())
    }
}
