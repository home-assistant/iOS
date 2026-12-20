import Foundation

/// A dashboard the profile offers to open on (`ha-pick-dashboard-row`): one the server generates,
/// or one of the user's own.
public struct ProfileDashboardChoice: Equatable, Hashable, Identifiable, Sendable {
    public enum Kind: Equatable, Hashable, Sendable {
        /// Named by the frontend, by its panel.
        case builtIn(ProfileBuiltInDashboard)
        /// Named by the user.
        case user(title: String)
    }

    /// The panel's address, what is saved as the default.
    public let urlPath: String
    public let kind: Kind
    /// The icon the panel or the dashboard has, as `mdi:name`.
    public let icon: String?

    public var id: String {
        urlPath
    }

    public init(urlPath: String, kind: Kind, icon: String?) {
        self.urlPath = urlPath
        self.kind = kind
        self.icon = icon
    }

    /// The server's own dashboards it has panels for, in the frontend's order.
    ///
    /// - Parameter panels: `get_panels`'s answer, the panels by their address.
    public static func builtIn(panels: HADashboardValue?) -> [ProfileDashboardChoice] {
        ProfileBuiltInDashboard.allCases.compactMap { dashboard in
            guard let panel = panels?[dashboard.rawValue] else {
                return nil
            }
            return ProfileDashboardChoice(
                urlPath: panel["url_path"]?.stringValue ?? dashboard.rawValue,
                kind: .builtIn(dashboard),
                icon: panel["icon"]?.stringValue
            )
        }
    }

    /// The user's own dashboards, as `lovelace/dashboards/list` lists them, without the ones only
    /// administrators may open when the user is not one.
    public static func userDashboards(_ dashboards: HADashboardValue?, isAdmin: Bool) -> [ProfileDashboardChoice] {
        (dashboards?.arrayValue ?? []).compactMap { dashboard in
            guard let urlPath = dashboard["url_path"]?.stringValue,
                  isAdmin || dashboard["require_admin"]?.boolValue != true else {
                return nil
            }
            return ProfileDashboardChoice(
                urlPath: urlPath,
                kind: .user(title: dashboard["title"]?.stringValue ?? urlPath),
                icon: dashboard["icon"]?.stringValue ?? Self.defaultIcon
            )
        }
    }

    /// The icon of a dashboard that has none of its own.
    public static let defaultIcon = "mdi:view-dashboard"
    /// The address of the dashboard the server makes for everyone, which the profile names
    /// "Overview" when it is the default.
    public static let lovelace = "lovelace"
}
