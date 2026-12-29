import Foundation
import Shared

/// A page of Home Assistant's settings the app draws from its own table, pushed over the screen it
/// was opened from: what the home's summaries of the system lead to, the lists of the home's
/// devices, entities, integrations and automations, the list of the system's pages and of the
/// developer tools. The registries' editors and the pages with an id are
/// ``NativeSettingsPage/registries(_:)``; the system's pages, the developer tools' tabs and the
/// discovery browsers are ``NativeSettingsPage/system(_:)``; the dashboards, their resources and
/// the energy configuration are ``NativeSettingsPage/dashboards(_:)``; the voice assistants' pages
/// are ``NativeSettingsPage/voice(_:)``.
enum NativeConfigPage: Hashable {
    case updates
    case repairs
    case devices
    case entities
    /// The integrations, with the devices they discovered at the top.
    case integrations
    case automations
    /// The automations that use a blueprint, until the user clears that filter.
    case automationsUsing(blueprint: String)
    case scenes
    case scripts
    /// The scripts that use a blueprint.
    case scriptsUsing(blueprint: String)
    case helpers
    /// The list of the system's pages.
    case system
    case analytics
    case about
    /// The developer tools' list, and the tabs the kit's route does not draw.
    case tools
    case toolsYAML
    case toolsAssist

    /// The pages without an id or a filter, each with the addresses the frontend opens it at, its own first:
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
        (.analytics, ["/config/analytics"]),
        (.about, ["/config/info"]),
        (.tools, ["/config/tools", "/developer-tools"]),
        (.toolsYAML, [ToolsTab.yaml.path, "/developer-tools/yaml"]),
        (.toolsAssist, [ToolsTab.assist.path, "/developer-tools/assist"]),
    ]

    /// The page's address on the server.
    var address: String {
        switch self {
        case let .automationsUsing(blueprint): Self.address(of: .automations, blueprint: blueprint)
        case let .scriptsUsing(blueprint): Self.address(of: .scripts, blueprint: blueprint)
        default: Self.fixedPages.first { $0.page == self }?.addresses.first ?? "/config"
        }
    }

    private static func address(of list: NativeConfigPage, blueprint: String) -> String {
        var components = URLComponents()
        components.path = list.address
        components.queryItems = [URLQueryItem(name: blueprintQuery, value: blueprint)]
        return components.string ?? list.address
    }

    private static let blueprintQuery = "blueprint"

    /// The page as an element of a native stack's path, told apart from the dashboards' views by
    /// its prefix.
    var route: String {
        Self.routePrefix + address
    }

    private static let routePrefix = "config:"

    /// The page an address is, with or without a slash at its end. Of its query only the blueprint
    /// counts, on the lists of what can use one.
    init?(address: String) {
        let path = address.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? address
        let page = path.count > 1 && path.hasSuffix("/") ? String(path.dropLast()) : path
        guard let match = Self.fixedPages.first(where: { $0.addresses.contains(page) }) else {
            return nil
        }
        let query = URLComponents(string: address)?.queryItems ?? []
        let blueprint = query.first { $0.name == Self.blueprintQuery }?.value ?? ""
        switch match.page {
        case .automations where !blueprint.isEmpty: self = .automationsUsing(blueprint: blueprint)
        case .scripts where !blueprint.isEmpty: self = .scriptsUsing(blueprint: blueprint)
        default: self = match.page
        }
    }

    /// The page a route of a native stack names.
    init?(route: String) {
        guard route.hasPrefix(Self.routePrefix) else {
            return nil
        }
        self.init(address: String(route.dropFirst(Self.routePrefix.count)))
    }
}
