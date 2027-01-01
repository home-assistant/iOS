import HADashboardUIKit
import SwiftUI

/// The details of the server's startup, as the frontend's `dialog-startup-progress` shows them,
/// under the system's bar. While the server starts: the step it is in, how many integrations are
/// set up and for how long it has been starting, a bar that fills while the integrations are set
/// up and sweeps otherwise, and the integrations being set up now. Once it runs: how long it took,
/// and the integrations that were the slowest. Either way, the integrations that failed, with a way
/// to the integrations page for whoever administers the server.
///
/// It is shown in a navigation stack of its own, in a sheet
/// (`dashboardStartupProgress(host:isPresented:)`). It follows the startup through
/// ``DashboardPanelsHost/bootstrapProgress()`` for as long as it is shown, set against
/// ``DashboardPanelsHost/coreState``, and waits on a spinner for the server's first word. A server
/// that has none (one from before it told of its startup) is shown by its core's state alone.
public struct DashboardStartupProgressPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var progress: BootstrapProgress?
    /// Whether the server said all it will of its startup, which for one that said nothing means
    /// there is nothing to wait for.
    @State private var hasNothingMoreToSay = false
    @State private var slowest: [IntegrationSetupTime] = []

    /// `/config/integrations/dashboard`: where the integrations that failed are seen to.
    static var integrationsPath: String { "/config/integrations/dashboard" }

    public init(host: Host) {
        self.host = host
    }

    /// What is shown; `nil` while the server's first word is waited for.
    private var shown: StartupProgressView? {
        guard progress != nil || hasNothingMoreToSay else {
            return nil
        }
        return StartupProgressView(progress: progress, coreState: host.coreState)
    }

    public var body: some View {
        let shown = shown
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if let shown {
                    if shown.finished {
                        HAAlertView(summary(shown), alertType: shown.failed.isEmpty ? .success : .warning)
                    } else if !shown.active.isEmpty {
                        list(strings.startup.active, of: shown.active.map(item))
                    }
                    if !shown.failed.isEmpty {
                        list(strings.startup.failed, of: shown.failed.map { item(domain: $0, duration: nil) })
                    }
                    if shown.finished, !slowest.isEmpty {
                        list(strings.startup.slowest, of: slowest.map(item))
                    }
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        // The theme's page colour all over, whatever shows the page: the sheet is given the same.
        .haThemedText()
        .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
        .haThemedNavigationTitle()
        // Kept in view while the integrations under it scroll, as the frontend's is, on the sheet's
        // own colour as the frontend's is on the dialog's: the page colour the sheet is given, so
        // that it does not stand out as a band. A material would make its text vibrant.
        .safeAreaInset(edge: .top, spacing: .zero) {
            if let shown, !shown.finished {
                HAStartupProgressStatus(
                    phase: strings.startup.phase(shown.phase),
                    detail: detail(shown),
                    value: shown.percent.map { Double($0) / 100 }
                )
                .padding(DesignSystem.Spaces.two)
                .haThemedText()
                .background(FrontendColors.primaryBackgroundColor.color)
            }
        }
        .dashboardBottomButtons {
            if let shown, !shown.failed.isEmpty, host.context.hass.user?.isAdmin == true {
                Button {
                    openIntegrations()
                } label: {
                    Text(strings.startup.openIntegrations)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondaryButton)
            }
        }
        .navigationTitle(strings.startup.details)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .task {
            // The server sends where it is at once.
            for await message in host.bootstrapProgress() {
                progress = BootstrapProgress(value: message)
            }
            hasNothingMoreToSay = !Task.isCancelled
        }
        .task(id: host.coreState == .running) {
            guard host.coreState == .running else {
                slowest = []
                return
            }
            if case let .success(setups) = await host.system(.integrationSetups) {
                slowest = IntegrationSetupTime.slowest(from: setups)
            }
        }
    }

    /// "{done} of {total} integrations set up · Starting for {seconds} s".
    private func detail(_ shown: StartupProgressView) -> String {
        let integrations = shown.total.map { strings.startup.integrations(shown.done, $0) }
            ?? strings.startup.integrationsUnknown
        guard let elapsed = shown.elapsed, elapsed != 0 else {
            return integrations
        }
        return "\(integrations) · \(strings.startup.elapsed(Int(elapsed.rounded())))"
    }

    /// What is said once the server runs: how long it took, and how many integrations failed.
    private func summary(_ shown: StartupProgressView) -> String {
        guard let elapsed = shown.elapsed, elapsed != 0 else {
            return strings.startup.phaseRunning
        }
        let seconds = Int(elapsed.rounded())
        return shown.failed.isEmpty
            ? strings.startup.started(seconds)
            : strings.startup.startedWithIssues(seconds, shown.failed.count)
    }

    private func list(_ title: String, of items: [HAStartupProgressItem]) -> some View {
        HAStartupProgressList(title: title, items: items) { item in
            DashboardIntegrationIcon(domain: item.id, size: HAStartupProgressList<EmptyView>.iconSize)
        }
    }

    private func item(_ time: IntegrationSetupTime) -> HAStartupProgressItem {
        // One decimal, as the frontend's `toFixed(1)` writes it.
        item(domain: time.domain, duration: strings.startup.seconds(String(format: "%.1f", time.seconds)))
    }

    private func item(domain: String, duration: String?) -> HAStartupProgressItem {
        HAStartupProgressItem(id: domain, name: host.context.presenter.integrationName(domain), duration: duration)
    }

    /// As the frontend does: goes to the integrations, and leaves the details.
    private func openIntegrations() {
        dismiss()
        host.context.perform(.navigate(path: Self.integrationsPath))
    }
}

#Preview("Setting up") {
    let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
    host.coreState = .notRunning
    host.bootstrapProgressMessages = [DashboardStartupPreviewFixtures.settingUp]
    return NavigationStack {
        DashboardStartupProgressPage(host: host)
    }
}

#Preview("Started, with failures") {
    let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
    host.bootstrapProgressMessages = [DashboardStartupPreviewFixtures.startedWithFailures]
    return NavigationStack {
        DashboardStartupProgressPage(host: host)
    }
}
