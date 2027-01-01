import HADashboardUIKit
import SwiftUI

/// The logs page of Home Assistant's settings (`ha-config-logs`), drawn the way the app's settings
/// are, at the address the frontend has it (`/config/logs`) with what its query says: whose logs
/// (`provider`), the search (`search`, or `filter` as it was called), and for Home Assistant
/// Core's the integrations and levels they are narrowed to and whether the raw log is shown
/// (`integration`, `level`, `raw`).
///
/// Home Assistant Core's errors are the system log (`system-log-card`): newest first, an entry
/// pushing its details, cleared from the bar's menu. Its raw log, and any other provider's, is the
/// log as it is written (`error-log-card`). On a server with a Supervisor the bar offers the
/// other providers and the installed apps; the menu downloads the log shown.
public struct DashboardSystemLogsPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    @State private var link: LogsLink
    @State private var state = DashboardSystemLoadState<[SystemLogEntry]>.loading
    /// The providers the bar offers: the built-in ones, then the installed apps once known.
    @State private var providers = LogsProvider.builtIn
    /// The server's components once it said them, which tell whether it runs a Supervisor.
    @State private var components: Set<String>?
    /// Why the server writes no log file, when it does not.
    @State private var logFileDisabledReason: LogFileDisabledReason?
    /// A provider the link asked for that the server does not have.
    @State private var missingProvider: String?
    @State private var isChoosingDownload = false
    @State private var failure: String?
    /// Counts the times the log shown was asked for again, which the raw log reads again on.
    @State private var reloads = 0

    /// - Parameter query: The query of the page's address, which says what is shown.
    public init(host: Host, query: SystemPagesQuery = SystemPagesQuery()) {
        self.host = host
        _link = State(initialValue: LogsLink(query: query))
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    private var core: SystemPagesCoreStrings {
        pagesStrings.core
    }

    private var hasSupervisor: Bool {
        (components ?? host.context.hass.components).contains("hassio")
    }

    private var isCore: Bool {
        link.provider == LogsProvider.coreKey
    }

    /// Whether the errors are shown, rather than a log as it is written.
    private var showsErrors: Bool {
        isCore && !link.raw
    }

    private var providerName: String {
        providers.first { $0.key == link.provider }?.name ?? link.provider
    }

    public var body: some View {
        Group {
            if showsErrors {
                errors
            } else {
                DashboardSystemRawLogView(
                    host: host,
                    link: link,
                    providerName: providerName,
                    hasSupervisor: hasSupervisor,
                    disabledReason: isCore && !hasSupervisor ? logFileDisabledReason : nil,
                    reloads: reloads
                )
            }
        }
        .searchable(text: $link.search, prompt: Text(strings.logsSearch))
        .navigationTitle(strings.logsTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if hasSupervisor {
                ToolbarItem(placement: .topBarTrailing) {
                    providerMenu
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                menu
            }
        }
        .sheet(isPresented: $isChoosingDownload) {
            DashboardLogsDownloadSheet(host: host, provider: link.provider, providerName: providerName)
                .modifier(host.surroundings())
        }
        .alert(
            core.logsProviderNotFound,
            isPresented: Binding(get: { missingProvider != nil }, set: { isPresented in
                if !isPresented {
                    missingProvider = nil
                }
            }),
            presenting: missingProvider
        ) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { provider in
            Text(core.logsProviderNotAvailable(provider))
        }
        .systemPagesFailureAlert($failure)
        .task {
            await loadProviders()
        }
        .task(id: showsErrors) {
            if showsErrors {
                await loadErrors()
            }
        }
    }

    // MARK: The bar

    /// `ha-generic-picker` of the providers: the one shown, and the others to pick.
    private var providerMenu: some View {
        Menu {
            Picker(core.logsProvider, selection: Binding(get: { link.provider }, set: { pick(provider: $0) })) {
                ForEach(providers) { provider in
                    Text(provider.name)
                        .tag(provider.key)
                }
            }
        } label: {
            Label(core.logsProvider, systemSymbol: .serverRack)
        }
    }

    private var menu: some View {
        Menu {
            if showsErrors {
                Section(strings.logsLevelFilter) {
                    ForEach(SystemLogLevel.filterable, id: \.self) { level in
                        // A button with a tick rather than a toggle: a toggle in a bar's menu
                        // here does not take a tap.
                        Button {
                            toggle(level)
                        } label: {
                            if link.levels.contains(level) {
                                Label(level.title(strings), systemSymbol: .checkmark)
                            } else {
                                Text(level.title(strings))
                            }
                        }
                    }
                }
            }
            Button {
                Task {
                    await reload()
                }
            } label: {
                Label(strings.refresh, systemSymbol: .arrowClockwise)
            }
            if isCore {
                Button {
                    link.raw.toggle()
                } label: {
                    Label(
                        link.raw ? core.logsShowCondensed : strings.logsShowRaw,
                        systemSymbol: link.raw ? .listBullet : .textAlignleft
                    )
                }
            }
            if canDownload {
                Button {
                    Task {
                        await download()
                    }
                } label: {
                    Label(core.logsDownload, systemSymbol: .arrowDownToLine)
                }
            }
            if showsErrors {
                Button(role: .destructive) {
                    Task {
                        await clear()
                    }
                } label: {
                    Label(strings.logsClear, systemSymbol: .trash)
                }
            }
        } label: {
            Label(strings.logsTitle, systemSymbol: .ellipsis)
        }
    }

    /// Core's log file can be downloaded unless the server writes none; the lines of an
    /// integration's live log are not a file the server serves.
    private var canDownload: Bool {
        if isCore, !link.integrations.isEmpty, link.raw {
            return false
        }
        return !(isCore && !hasSupervisor && logFileDisabledReason != nil)
    }

    // MARK: The errors

    private var errors: some View {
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
    }

    private func list(_ entries: [SystemLogEntry]) -> some View {
        let shown = entries.filter { link.shows($0) && $0.matches(search: link.search) }
        let timeFormat = DashboardLogTimeFormat(presenter: host.context.presenter, now: now ?? Date())
        return HAInsetList {
            if !link.integrations.isEmpty {
                Section(strings.logsIntegration) {
                    ForEach(link.integrations, id: \.self) { domain in
                        HStack {
                            Text(host.context.presenter.integrationName(domain))
                            Spacer(minLength: 8)
                            Button {
                                link.integrations.removeAll { $0 == domain }
                            } label: {
                                Label(core.clearFilters, systemSymbol: .xmarkCircleFill)
                                    .labelStyle(.iconOnly)
                            }
                            .buttonStyle(.haBorderless)
                            .tint(Color(uiColor: .tertiaryLabel))
                        }
                    }
                }
            }
            Section {
                if shown.isEmpty {
                    Text(emptyText(of: entries))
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
        .refreshable {
            await loadErrors()
        }
    }

    /// What the list says when it shows nothing, as `system-log-card` words it: nothing logged,
    /// nothing for the search, nothing for the one integration picked, or nothing for the filters.
    private func emptyText(of entries: [SystemLogEntry]) -> String {
        if entries.isEmpty {
            return strings.logsNoIssues
        }
        if !link.search.isEmpty {
            return core.logsNoIssuesSearch(link.search)
        }
        if link.levels.isEmpty, link.integrations.count == 1, let domain = link.integrations.first {
            return core.logsNoIssuesIntegration(host.context.presenter.integrationName(domain))
        }
        return core.logsNoIssuesFilters
    }

    // MARK: What the page does

    private func toggle(_ level: SystemLogLevel) {
        if link.levels.contains(level) {
            link.levels.removeAll { $0 == level }
        } else {
            // In the order the frontend lists them, most severe first.
            link.levels = LogsLink.levels.filter { link.levels.contains($0) || $0 == level }
        }
    }

    /// Picking another provider starts from nothing, as the frontend's picker does: no search and
    /// no filters, the raw log kept as it was for Core.
    private func pick(provider: String) {
        guard provider != link.provider else {
            return
        }
        link = LogsLink(provider: provider, raw: provider == LogsProvider.coreKey && link.raw)
    }

    private func reload() async {
        if showsErrors {
            await loadErrors()
        } else {
            reloads += 1
        }
    }

    /// The apps whose logs the Supervisor keeps, and whether the server writes a log file. A
    /// provider the link asked for that is none of them is said to be missing, and Core's shown.
    private func loadProviders() async {
        if case let .success(configuration) = await host.systemPages(.coreConfig) {
            logFileDisabledReason = LogFileDisabledReason(configuration: configuration)
            components = CoreConfiguration(value: configuration).components
        }
        guard hasSupervisor else {
            if !isCore {
                missingProvider = link.provider
                link = LogsLink(search: link.search)
            }
            return
        }
        if case let .success(value) = await host.systemPages(.installedApps) {
            providers = LogsProvider.builtIn + LogsProvider.apps(in: value)
        }
        if !providers.contains(where: { $0.key == link.provider }) {
            missingProvider = link.provider
            link = LogsLink(search: link.search)
        }
    }

    private func loadErrors() async {
        switch await host.systemPages(.systemLog) {
        case let .success(value):
            // Newest first, as the frontend sorts them.
            state = .loaded(SystemLogEntry.entries(in: value).sorted { $0.timestamp > $1.timestamp })
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }

    /// `system_log.clear`, then an empty list, as the frontend's button leaves it.
    private func clear() async {
        switch await host.systemPages(.clearSystemLog) {
        case .success:
            state = .loaded([])
        case let .failure(error):
            failure = error.message ?? panelStrings.errorLabel
        }
    }

    /// On a server with a Supervisor the number of lines is asked first (`dialog-download-logs`);
    /// without one, Core's log file is opened through a signed address.
    private func download() async {
        guard !hasSupervisor else {
            isChoosingDownload = true
            return
        }
        switch await DashboardLogsDownload.url(of: LogsPaths.coreDownload(hasSupervisor: false), host: host) {
        case let .success(url):
            openURL(url)
        case let .failure(error):
            failure = error.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardSystemLogsPage(host: DashboardSystemPagesPreviewHost())
    }
}

#Preview("Raw log") {
    NavigationStack {
        DashboardSystemLogsPage(host: DashboardSystemPagesPreviewHost(), query: SystemPagesQuery("raw=1"))
    }
}
