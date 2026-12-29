import Foundation

/// A dashboard shown as a CarPlay tab: which one, and on which server.
public struct CarPlayDashboardTab: Equatable, Hashable {
    /// The address of the built-in home dashboard.
    public static let homePath = "home"

    private static let separator: Character = "|"

    /// The server the dashboard is on, or `nil` for the server selected in the CarPlay settings,
    /// whichever that is.
    public let serverId: String?
    /// The first component of the dashboard's address (`home`, `lovelace`, `dashboard-kitchen`).
    public let path: String

    public init(serverId: String?, path: String) {
        self.serverId = serverId
        self.path = path
    }

    /// Reads what ``storedValue`` wrote.
    init?(storedValue: String) {
        let parts = storedValue.split(separator: Self.separator, maxSplits: 1, omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[1].isEmpty else { return nil }
        self.serverId = parts[0].isEmpty ? nil : String(parts[0])
        self.path = String(parts[1])
    }

    var storedValue: String {
        (serverId ?? "") + String(Self.separator) + path
    }

    public var isHome: Bool {
        path == Self.homePath
    }

    /// The dashboards the app knows a server has that can be added as a tab. The home dashboard
    /// is always one of the built-in tabs, so it is only listed when there is more than one server
    /// to choose it from.
    public static func available(for server: Server) -> [CarPlayDashboardTab] {
        panels(for: server)
            .filter { panel in
                panel.component == AppPanel.lovelaceComponent
                    || (panel.path == homePath && Current.servers.all.count > 1)
            }
            .map { CarPlayDashboardTab(serverId: server.identifier.rawValue, path: $0.path) }
            .filter { CarPlayTab.dashboard($0).isAvailable }
    }

    /// The dashboard's name in the car, where there is little room for it.
    public var name: String {
        if isHome {
            return L10n.CarPlay.Navigation.Tab.home
        }
        guard let title = panel?.title, !title.isEmpty else { return path }
        return title
    }

    /// The dashboard's name among the tabs being configured, with the server it is on when there
    /// is more than one.
    public var detailedName: String {
        guard let serverId, Current.servers.all.count > 1,
              let server = Current.servers.server(forServerIdentifier: serverId) else {
            return name
        }
        return "\(name) (\(server.info.name))"
    }

    /// The icon the server gives the dashboard, by its Material Design name.
    public var iconName: String? {
        panel?.icon
    }

    private var panel: AppPanel? {
        guard let serverId, let server = Current.servers.server(forServerIdentifier: serverId) else { return nil }
        return Self.panels(for: server).first { $0.path == path }
    }

    private static func panels(for server: Server) -> [AppPanel] {
        do {
            return try AppPanel.panels(serverId: server.identifier.rawValue) ?? []
        } catch {
            Current.Log.error("Failed to read the dashboards of a server for CarPlay: \(error)")
            return []
        }
    }
}
