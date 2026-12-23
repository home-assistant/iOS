import Foundation
import Shared

/// A page of Home Assistant's settings the app draws, pushed over the screen it was opened from:
/// one of the registries' pages (the areas, labels, people, zones, users, a device, an integration,
/// a helper's form), which the kit reads from the address in full, its ids and its query, or one of
/// the app's own table.
enum NativeSettingsPage: Hashable {
    case registries(RegistriesRoute)
    case config(NativeConfigPage)

    /// What a registries' page starts with as an element of a native stack's path, as a page of
    /// the app's table starts with `config:`.
    static let registriesRoutePrefix = "registries:"

    /// Addresses the frontend also opens a registries' page at, by the one the kit reads.
    private static let aliases = ["/config/integrations/add": "/config/integrations/dashboard/add"]

    /// The page an address is, its query included: a registries' page reads it (`?domain=`).
    init?(address: String) {
        if let route = RegistriesRoute(address: Self.canonical(address)) {
            self = .registries(route)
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

    private static let kitRoutePrefixes = [registriesRoutePrefix]

    /// The page of a route without its prefix, which is empty for a route of the app's own table.
    private static func page(prefix: String, address: String) -> NativeSettingsPage? {
        switch prefix {
        case registriesRoutePrefix:
            RegistriesRoute(address: address).map(NativeSettingsPage.registries)
        default:
            NativeConfigPage(route: address).map(NativeSettingsPage.config)
        }
    }

    /// The page's address on the server, with the query it reads.
    // periphery:ignore - the tests read it, to check that an address and its page lead to each other
    var address: String {
        switch self {
        case let .registries(route): route.address
        case let .config(page): page.address
        }
    }

    /// The page as an element of a native stack's path, told apart from the dashboards' views by
    /// its prefix.
    var route: String {
        switch self {
        case let .registries(route): Self.registriesRoutePrefix + route.address
        case let .config(page): page.route
        }
    }

    /// An address with its path as the kit reads it, and its query as it came.
    private static func canonical(_ address: String) -> String {
        guard let end = address.firstIndex(where: { $0 == "?" || $0 == "#" }) else {
            return aliases[address] ?? address
        }
        let path = String(address[..<end])
        return (aliases[path] ?? path) + address[end...]
    }
}
