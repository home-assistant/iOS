import Foundation
import Shared

/// A page of Home Assistant's settings the app draws from its own table, pushed over the screen it
/// was opened from: what the home's summaries of the system lead to, the lists of the home's
/// devices, entities, integrations and automations, the system's pages and the developer tools.
/// The registries' editors and the pages with an id are ``NativeSettingsPage/registries(_:)``.
enum NativeConfigPage: Hashable {
    case updates
    case repairs
    case devices
    case entities
    /// The integrations, with the devices they discovered at the top.
    case integrations
    case automations
    case scenes
    case scripts
    case helpers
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

    /// The pages without an id, each with the addresses the frontend opens it at, its own first:
    /// the tabs a page opens on, and the developer tools' addresses from before they moved into
    /// the settings, lead to the same page.
    static let fixedPages: [(page: NativeConfigPage, addresses: [String])] = [
        (.updates, ["/config/updates"]),
        (.repairs, ["/config/repairs"]),
        (.devices, ["/config/devices/dashboard", "/config/devices"]),
        (.entities, ["/config/entities"]),
        (.integrations, ["/config/integrations/dashboard", "/config/integrations"]),
        (.automations, ["/config/automation/dashboard", "/config/automation"]),
        (.scenes, ["/config/scene/dashboard", "/config/scene"]),
        (.scripts, ["/config/script/dashboard", "/config/script"]),
        (.helpers, ["/config/helpers"]),
        (.system, ["/config/system"]),
        (.general, ["/config/general"]),
        (.logs, ["/config/logs"]),
        (.network, ["/config/network"]),
        (.storage, ["/config/storage"]),
        (.hardware, ["/config/hardware"]),
        (.backups, ["/config/backup", "/config/backup/overview", "/config/backup/backups"]),
        (.analytics, ["/config/analytics"]),
        (.about, ["/config/info"]),
        (
            .voiceAssistants,
            ["/config/voice-assistants", "/config/voice-assistants/assistants", "/config/voice-assistants/expose"]
        ),
        (.dashboards, ["/config/lovelace/dashboards"]),
        (.energy, ["/config/energy"]),
        (.tools, ["/config/tools", "/developer-tools"]),
        (.toolsStates, [ToolsTab.state.path, "/developer-tools/state"]),
        (.toolsActions, [ToolsTab.action.path, "/developer-tools/action", "/developer-tools/service"]),
        (.toolsTemplate, [ToolsTab.template.path, "/developer-tools/template"]),
        (.toolsEvents, [ToolsTab.event.path, "/developer-tools/event"]),
        (.toolsStatistics, [ToolsTab.statistics.path, "/developer-tools/statistics"]),
        (.toolsYAML, [ToolsTab.yaml.path, "/developer-tools/yaml"]),
        (.toolsAssist, [ToolsTab.assist.path, "/developer-tools/assist"]),
    ]

    /// The page's address on the server.
    var address: String {
        Self.fixedPages.first { $0.page == self }?.addresses.first ?? "/config"
    }

    /// The page as an element of a native stack's path, told apart from the dashboards' views by
    /// its prefix.
    var route: String {
        Self.routePrefix + address
    }

    private static let routePrefix = "config:"

    /// The page an address is, whatever its query says, with or without a slash at its end.
    init?(address: String) {
        let path = address.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? address
        let page = path.count > 1 && path.hasSuffix("/") ? String(path.dropLast()) : path
        guard let match = Self.fixedPages.first(where: { $0.addresses.contains(page) }) else {
            return nil
        }
        self = match.page
    }

    /// The page a route of a native stack names.
    init?(route: String) {
        guard route.hasPrefix(Self.routePrefix) else {
            return nil
        }
        self.init(address: String(route.dropFirst(Self.routePrefix.count)))
    }
}
