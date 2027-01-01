import HADashboardUIKit
import SwiftUI

/// A log as it is written (`error-log-card`): its last lines, newest at the bottom, selectable,
/// narrowed to the lines the search finds.
///
/// Home Assistant Core's on a server without a Supervisor is its log file, read once; a
/// provider's on a server with one is its last lines through the Supervisor, read once (the
/// frontend then follows the log as it grows over a streamed answer, which a host is not asked
/// for here: the bar's refresh reads it again). With integrations picked for Core, the lines are
/// the ones those integrations write, as the server sends them from now on.
struct DashboardSystemRawLogView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject var host: Host
    let link: LogsLink
    let providerName: String
    /// Whether the server runs a Supervisor, which every log is then read through.
    let hasSupervisor: Bool
    /// Why there is no log file to show, when the server writes none.
    let disabledReason: LogFileDisabledReason?
    /// Changes when the log is to be read again.
    let reloads: Int
    @State private var state = DashboardSystemLoadState<[String]>.loading
    /// Whether the lines come as they are written.
    @State private var isLive = false

    /// How many of a log file's last lines are kept, so that a long file stays quick to scroll.
    private static var keptLineCount: Int {
        5000
    }

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    private var isIntegrationLog: Bool {
        link.provider == LogsProvider.coreKey && !link.integrations.isEmpty
    }

    /// What tells one log from another: the provider, the integrations, and the times it was
    /// asked for again.
    private var source: String {
        "\(link.provider)|\(link.integrations.joined(separator: ","))|\(hasSupervisor)|\(reloads)"
    }

    var body: some View {
        Group {
            if disabledReason != nil {
                ScrollView {
                    HAAlertView(strings.logsFileDisabledEnvironment, alertType: .warning)
                        .padding(DesignSystem.Spaces.two)
                }
            } else {
                switch state {
                case let .loaded(lines):
                    log(lines)
                case .loading:
                    DashboardSystemLoadingView(failure: nil)
                case let .failed(message):
                    DashboardSystemLoadingView(failure: .some(message))
                }
            }
        }
        .task(id: source) {
            guard disabledReason == nil else {
                return
            }
            await load()
        }
    }

    @ViewBuilder
    private func log(_ lines: [String]) -> some View {
        let shown = link.search.isEmpty ? lines : lines.filter { $0.localizedCaseInsensitiveContains(link.search) }
        if shown.isEmpty {
            HAEmptyStateView(icon: .textBoxOutlineIcon, description: emptyText(of: lines))
        } else {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(shown.enumerated()), id: \.offset) { index, line in
                            Text(line)
                                .haFont(.caption.monospaced())
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id(index)
                        }
                    }
                    .textSelection(.enabled)
                    .padding()
                }
                .onAppear {
                    proxy.scrollTo(shown.count - 1, anchor: .bottom)
                }
                .onChange(of: shown.count) { count in
                    // A live log stays on its newest line.
                    if isLive {
                        proxy.scrollTo(count - 1, anchor: .bottom)
                    }
                }
            }
            .overlay(alignment: .topTrailing) {
                if isLive {
                    Label(strings.logsLive, systemSymbol: .dotRadiowavesLeftAndRight)
                        .haFont(.caption.weight(.medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.thinMaterial, in: Capsule())
                        .padding(DesignSystem.Spaces.one)
                }
            }
        }
    }

    private func emptyText(of lines: [String]) -> String {
        if !lines.isEmpty {
            return strings.logsNoIssuesSearch(link.search)
        }
        if isIntegrationLog {
            let names = link.integrations.map { host.context.presenter.integrationName($0) }
            return strings.logsIntegrationWaiting(names.formatted(.list(type: .and)))
        }
        return strings.logsNoErrors
    }

    private func load() async {
        isLive = false
        if isIntegrationLog {
            await follow()
            return
        }
        state = .loading
        let request: SystemPagesServerRequest = hasSupervisor
            ? .supervisorLog(provider: link.provider, lines: LogsPaths.shownLineCount, boot: 0)
            : .errorLog
        switch await host.systemPages(request) {
        case let .success(value):
            state = .loaded(Self.lines(of: value.stringValue ?? ""))
        case let .failure(error):
            state = .failed(strings.logsFailedGetLogs(providerName, error.message ?? panelStrings.errorLabel))
        }
    }

    /// The lines the picked integrations write (`system_log/subscribe_raw`), for as long as the
    /// log is shown: the recent ones first, then each as it is written.
    private func follow() async {
        state = .loaded([])
        isLive = true
        let streams = link.integrations.map { host.systemPagesEvents(.integrationLog(integration: $0)) }
        for await batch in Self.merged(streams) {
            let lines = (batch.stringArrayValue ?? []).flatMap { Self.lines(of: $0) }
            state = .loaded(Array(((state.value ?? []) + lines).suffix(Self.keptLineCount)))
        }
        isLive = false
    }

    /// Several logs as one, each line as it comes, until all of them end.
    private static func merged(_ streams: [AsyncStream<HADashboardValue>]) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            let task = Task {
                await withTaskGroup(of: Void.self) { group in
                    for stream in streams {
                        group.addTask {
                            for await value in stream {
                                continuation.yield(value)
                            }
                        }
                    }
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    /// A log's text as lines, without the colours a terminal would draw it in.
    static func lines(of text: String) -> [String] {
        let plain = text.replacingOccurrences(of: "\u{1B}\\[[0-9;]*m", with: "", options: .regularExpression)
        var lines = plain.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        while lines.last?.isEmpty == true {
            lines.removeLast()
        }
        return Array(lines.suffix(keptLineCount))
    }
}

#Preview {
    NavigationStack {
        DashboardSystemRawLogView(
            host: DashboardSystemPagesPreviewHost(),
            link: LogsLink(raw: true),
            providerName: "Home Assistant Core",
            hasSupervisor: true,
            disabledReason: nil,
            reloads: 0
        )
    }
}
