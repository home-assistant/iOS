import Foundation

/// A page of Home Assistant's settings the app draws itself, pushed over the screen it was opened
/// from: what the home's summaries of the system lead to, and the pages about the home's
/// registries.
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

    /// The pages without an id, each with the addresses the frontend opens it at, its own first.
    private static let fixedPages: [(page: NativeConfigPage, addresses: [String])] = [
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

    /// The page an address is, whatever its query says.
    init?(address: String) {
        let page = address.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? address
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
