import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each of the core's settings pages of the system pages' folder the snapshot tests draw, on the
/// fixture host, once it has read what it shows.
enum SystemPagesCoreSnapshotPage: String, CaseIterable {
    /// Home Assistant Core's errors, on a server with a Supervisor: the bar offers the providers.
    case logs
    /// The errors narrowed to an integration and a level that leave nothing.
    case logsFiltered = "logs-filtered"
    /// Core's raw log, on a server without a Supervisor.
    case logsRaw = "logs-raw"
    /// The Supervisor's log.
    case logsSupervisor = "logs-supervisor"
    /// The lines an integration writes, as they come.
    case logsIntegration = "logs-integration"
    /// The home's information, every card.
    case general
    /// The same on a server whose settings are written in YAML: nothing can be changed.
    case generalYAML = "general-yaml"
    /// The restart dialog, on a server with a Supervisor: every option.
    case restart
    /// The system information, once every check has ended.
    case systemInformation = "system-information"
    /// The integrations' startup times.
    case integrationStartup = "integration-startup"
    /// Home Assistant Labs, a feature on and two off.
    case labs
    /// Asking before a preview feature is turned on, on a server that backs up.
    case labsEnable = "labs-enable"
    /// The AI tasks' preferences and the Model Context Protocol server's addresses.
    case ai
    /// The same without the server's integration, on a server that has no AI tasks either.
    case aiDisabled = "ai-disabled"
    /// The entity ID format, with its examples.
    case entityIdFormat = "entity-id-format"

    /// Taller than a phone where the page is long, so the whole of it is drawn.
    var size: CGSize {
        switch self {
        case .general, .generalYAML, .systemInformation, .labs, .ai: CGSize(width: 402, height: 1300)
        default: PanelSnapshotRenderer.phone
        }
    }

    /// The page on a host of its own, in a stack, as the app pushes it.
    @MainActor
    func view() -> some View {
        let host = DashboardSystemPagesPreviewHost()
        let route: SystemPagesRoute
        switch self {
        case .logs:
            route = .logs(SystemPagesQuery())
        case .logsFiltered:
            route = .logs(SystemPagesQuery("integration=zha&level=critical"))
        case .logsRaw:
            host.answers["get_config"] = SystemPagesCoreFixtures.coreConfigWithoutSupervisor
            route = .logs(SystemPagesQuery("raw=1"))
        case .logsSupervisor:
            route = .logs(SystemPagesQuery("provider=supervisor"))
        case .logsIntegration:
            route = .logs(SystemPagesQuery("integration=hue&raw=1"))
        case .general:
            route = .general
        case .generalYAML:
            host.answers["get_config"] = DashboardSystemPreviewServer.coreConfiguration
                .merging(["config_source": "yaml"])
            route = .general
        case .systemInformation:
            route = .systemInformation
        case .labs:
            route = .labs(SystemPagesQuery())
        case .ai:
            route = .ai
        case .aiDisabled:
            host.answers["ai_task/preferences/get"] = nil
            host.answers["get_config"] = ["components": ["backup", "recorder", "labs"], "version": "2026.12.3"]
            host.answers["config_entries/get"] = []
            route = .ai
        case .entityIdFormat:
            route = .entityIdFormat
        case .labsEnable:
            return AnyView(
                NavigationStack {
                    DashboardLabsEnableView(
                        host: host,
                        confirmation: "This preview feature is stable but may evolve based on feedback. "
                            + "Enabling it may affect your setup, and changes may persist after disabling."
                    ) { _ in }
                }
                .environmentObject(host.context)
                .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
            )
        case .integrationStartup:
            return AnyView(
                NavigationStack {
                    DashboardIntegrationStartupPage(host: host)
                }
                .environmentObject(host.context)
                .offlineImages()
            )
        case .restart:
            return AnyView(
                NavigationStack {
                    DashboardRestartPage(host: host)
                }
                .environmentObject(host.context)
            )
        }
        return AnyView(view(of: route, host: host))
    }

    @MainActor
    private func view(of route: SystemPagesRoute, host: DashboardSystemPagesPreviewHost) -> some View {
        NavigationStack {
            SystemPagesRouteView(route: route, host: host)
        }
        .environmentObject(host.context)
        .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
        // A map's tiles come from Apple's servers after the page is drawn.
        .environment(\.systemPagesDrawsMaps, false)
    }
}
