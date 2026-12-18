import Foundation

/// A page of Home Assistant's settings the app draws itself, pushed over the screen it was opened
/// from: what the home's summaries of the system lead to.
enum NativeConfigPage: String, CaseIterable {
    case updates
    case repairs
    /// The integrations page, for the devices they discovered: what the summary counts.
    case discoveredDevices

    /// The page's address on the server.
    var address: String {
        switch self {
        case .updates: "/config/updates"
        case .repairs: "/config/repairs"
        case .discoveredDevices: "/config/integrations/dashboard"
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
        guard let match = Self.allCases.first(where: { $0.address == page }) else {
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
