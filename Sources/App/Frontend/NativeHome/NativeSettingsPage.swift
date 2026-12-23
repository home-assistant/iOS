import Foundation
import Shared

/// A page of Home Assistant's settings the app draws, pushed over the screen it was opened from:
/// one of the registries' pages (the areas, labels, people, zones, users, a device, an integration,
/// a helper's form) or of the system's (the backups, the logs, the network, the developer tools,
/// the discovery browsers), which the kit reads from the address in full, its ids and its query,
/// or one of the app's own table.
enum NativeSettingsPage: Hashable {
    case registries(RegistriesRoute)
    case system(SystemPagesRoute)
    case config(NativeConfigPage)

    /// What a registries' page starts with as an element of a native stack's path, as a page of
    /// the app's table starts with `config:`.
    static let registriesRoutePrefix = "registries:"
    /// What a system's page starts with as an element of a native stack's path.
    static let systemRoutePrefix = "system:"

    /// Addresses the frontend also opens a kit's page at, by the one the kit reads: the
    /// integrations to add, and performing an action from when it was calling a service.
    private static let aliases = [
        "/config/integrations/add": "/config/integrations/dashboard/add",
        "/developer-tools/service": "/config/tools/action",
        "/config/developer-tools/service": "/config/tools/action",
        "/config/tools/service": "/config/tools/action",
    ]

    /// The page an address is, its query included: a registries' page reads it (`?domain=`), as a
    /// system's does (`?search=`, `?provider=`, `?dialog=system-health`). The kit's pages are
    /// asked before the app's table, whose older pages they take the place of.
    init?(address: String) {
        let canonical = Self.canonical(address)
        if let route = RegistriesRoute(address: canonical) {
            self = .registries(route)
        } else if let route = SystemPagesRoute(address: canonical) {
            self = .system(route)
        } else if let page = NativeConfigPage(address: address) {
            self = .config(page)
        } else {
            return nil
        }
    }

    /// The page a route of a native stack names. A route that starts as one of the kit's pages does
    /// is that kind of page or none.
    init?(route: String) {
        let prefix = Self.kitRoutePrefixes.first(where: route.hasPrefix) ?? ""
        guard let page = Self.page(prefix: prefix, address: String(route.dropFirst(prefix.count))) else {
            return nil
        }
        self = page
    }

    private static let kitRoutePrefixes = [registriesRoutePrefix, systemRoutePrefix]

    /// The page of a route without its prefix, which is empty for a route of the app's own table.
    private static func page(prefix: String, address: String) -> NativeSettingsPage? {
        switch prefix {
        case registriesRoutePrefix:
            RegistriesRoute(address: address).map(NativeSettingsPage.registries)
        case systemRoutePrefix:
            SystemPagesRoute(address: address).map(NativeSettingsPage.system)
        default:
            NativeConfigPage(route: address).map(NativeSettingsPage.config)
        }
    }

    /// The page's address on the server, with the query it reads.
    // periphery:ignore - the tests read it, to check that an address and its page lead to each other
    var address: String {
        switch self {
        case let .registries(route): route.address
        case let .system(route): route.address
        case let .config(page): page.address
        }
    }

    /// The page as an element of a native stack's path, told apart from the dashboards' views by
    /// its prefix.
    var route: String {
        switch self {
        case let .registries(route): Self.registriesRoutePrefix + route.address
        case let .system(route): Self.systemRoutePrefix + route.address
        case let .config(page): page.route
        }
    }

    /// A page is told from another by what it is in a stack's path: a system's route is told apart
    /// by its address.
    func hash(into hasher: inout Hasher) {
        hasher.combine(route)
    }

    /// An address with its path as the kit reads it, and its query as it came.
    private static func canonical(_ address: String) -> String {
        let end = address.firstIndex { $0 == "?" || $0 == "#" } ?? address.endIndex
        let path = address[..<end]
        // The kit reads its own addresses with or without a slash at their end.
        let name = path.hasSuffix("/") ? path.dropLast() : path
        return (aliases[String(name)] ?? String(path)) + address[end...]
    }
}
