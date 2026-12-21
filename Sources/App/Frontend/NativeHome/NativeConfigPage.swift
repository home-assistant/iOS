import Foundation
import Shared

/// A page of Home Assistant's settings the app draws itself, pushed over the screen it was opened
/// from: what the home's summaries of the system lead to.
enum NativeConfigPage: String, CaseIterable {
    case updates
    case repairs
    /// The integrations page, for the devices they discovered: what the summary counts.
    case discoveredDevices
    /// The system's pages.
    case system
    case general
    case logs
    case network
    case storage
    case hardware
    case backups
    case analytics
    case about
    /// The voice assistants: the Assist pipelines, and what each assistant is given.
    case voiceAssistants
    /// The dashboards, built-in and the users' own.
    case dashboards
    /// What the energy dashboard reads.
    case energy
    /// The developer tools, and each of their tabs the app draws.
    case tools
    case toolsStates
    case toolsActions
    case toolsTemplate
    case toolsEvents
    case toolsStatistics
    case toolsYAML
    case toolsAssist

    /// The page's address on the server.
    var address: String {
        switch self {
        case .updates: "/config/updates"
        case .repairs: "/config/repairs"
        case .discoveredDevices: "/config/integrations/dashboard"
        case .system: "/config/system"
        case .general: "/config/general"
        case .logs: "/config/logs"
        case .network: "/config/network"
        case .storage: "/config/storage"
        case .hardware: "/config/hardware"
        case .backups: "/config/backup"
        case .analytics: "/config/analytics"
        case .about: "/config/info"
        case .voiceAssistants: "/config/voice-assistants"
        case .dashboards: "/config/lovelace/dashboards"
        case .energy: "/config/energy"
        case .tools: "/config/tools"
        case .toolsStates: ToolsTab.state.path
        case .toolsActions: ToolsTab.action.path
        case .toolsTemplate: ToolsTab.template.path
        case .toolsEvents: ToolsTab.event.path
        case .toolsStatistics: ToolsTab.statistics.path
        case .toolsYAML: ToolsTab.yaml.path
        case .toolsAssist: ToolsTab.assist.path
        }
    }

    /// Other addresses the frontend gives the same page: the tabs a page opens on, and the
    /// developer tools' addresses from before they moved into the settings.
    private var otherAddresses: [String] {
        switch self {
        case .backups: ["/config/backup/overview", "/config/backup/backups"]
        case .voiceAssistants: ["/config/voice-assistants/assistants", "/config/voice-assistants/expose"]
        case .tools: ["/developer-tools"]
        case .toolsStates: ["/developer-tools/state"]
        case .toolsActions: ["/developer-tools/action", "/developer-tools/service"]
        case .toolsTemplate: ["/developer-tools/template"]
        case .toolsEvents: ["/developer-tools/event"]
        case .toolsStatistics: ["/developer-tools/statistics"]
        case .toolsYAML: ["/developer-tools/yaml"]
        case .toolsAssist: ["/developer-tools/assist"]
        default: []
        }
    }

    /// The page as an element of a native stack's path, told apart from the dashboards' views by
    /// its prefix.
    var route: String {
        Self.routePrefix + rawValue
    }

    private static let routePrefix = "config:"

    /// The page an address is, whatever its query says.
    init?(address: String) {
        let page = address.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? address
        let trimmed = page.count > 1 && page.hasSuffix("/") ? String(page.dropLast()) : page
        guard let match = Self.allCases.first(where: { $0.address == trimmed || $0.otherAddresses.contains(trimmed) }) else {
            return nil
        }
        self = match
    }

    /// The page a route of a native stack names.
    init?(route: String) {
        guard route.hasPrefix(Self.routePrefix) else {
            return nil
        }
        self.init(rawValue: String(route.dropFirst(Self.routePrefix.count)))
    }
}
