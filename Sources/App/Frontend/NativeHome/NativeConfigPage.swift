import Foundation
import Shared

/// A page of Home Assistant's settings the app draws itself, pushed over the screen it was opened
/// from: what the home's summaries of the system lead to, the pages about the home's registries,
/// the system's pages and the developer tools.
enum NativeConfigPage: Hashable {
    case updates
    case repairs
    /// The areas and floors.
    case areas
    /// An area's page, by the area's id.
    case area(String)
    case devices
    /// A device's page, by the device's id.
    case device(String)
    case entities
    /// The integrations, with the devices they discovered at the top.
    case integrations
    /// An integration's page, by its domain.
    case integration(String)
    case automations
    case scenes
    case scripts
    case helpers
    case labels
    case tags
    case people
    case zones
    case users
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
        (.areas, ["/config/areas/dashboard", "/config/areas"]),
        (.devices, ["/config/devices/dashboard", "/config/devices"]),
        (.entities, ["/config/entities"]),
        (.integrations, ["/config/integrations/dashboard", "/config/integrations"]),
        (.automations, ["/config/automation/dashboard", "/config/automation"]),
        (.scenes, ["/config/scene/dashboard", "/config/scene"]),
        (.scripts, ["/config/script/dashboard", "/config/script"]),
        (.helpers, ["/config/helpers"]),
        (.labels, ["/config/labels"]),
        (.tags, ["/config/tags"]),
        (.people, ["/config/person"]),
        (.zones, ["/config/zone"]),
        (.users, ["/config/users"]),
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

    /// What the addresses of the pages with an id start with, the id following.
    private enum Prefix {
        static let area = "/config/areas/area/"
        static let device = "/config/devices/device/"
        static let integration = "/config/integrations/integration/"
    }

    /// The page's address on the server.
    var address: String {
        switch self {
        case let .area(areaId): Prefix.area + areaId
        case let .device(deviceId): Prefix.device + deviceId
        case let .integration(domain): Prefix.integration + domain
        default: Self.fixedPages.first { $0.page == self }?.addresses.first ?? "/config"
        }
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
        let page = path.count > 1 && path.hasSuffix("/") && !Self.endsAnIdPrefix(path) ? String(path.dropLast()) : path
        if let match = Self.fixedPages.first(where: { $0.addresses.contains(page) }) {
            self = match.page
        } else if let areaId = Self.id(in: page, after: Prefix.area) {
            self = .area(areaId)
        } else if let deviceId = Self.id(in: page, after: Prefix.device) {
            self = .device(deviceId)
        } else if let domain = Self.id(in: page, after: Prefix.integration) {
            self = .integration(domain)
        } else {
            return nil
        }
    }

    /// The page a route of a native stack names.
    init?(route: String) {
        guard route.hasPrefix(Self.routePrefix) else {
            return nil
        }
        self.init(address: String(route.dropFirst(Self.routePrefix.count)))
    }

    /// Whether an address is a page-with-an-id's prefix with no id after it, which is no page.
    private static func endsAnIdPrefix(_ address: String) -> Bool {
        [Prefix.area, Prefix.device, Prefix.integration].contains(address)
    }

    /// The id an address names after a prefix: one component, not empty.
    private static func id(in address: String, after prefix: String) -> String? {
        guard address.hasPrefix(prefix) else {
            return nil
        }
        let id = String(address.dropFirst(prefix.count))
        guard !id.isEmpty, !id.contains("/") else {
            return nil
        }
        return id.removingPercentEncoding ?? id
    }
}
