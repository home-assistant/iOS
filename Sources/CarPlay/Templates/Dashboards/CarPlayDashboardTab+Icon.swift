import Shared

extension CarPlayDashboardTab {
    /// The icon the server gives the dashboard, or the one the frontend gives those without.
    var icon: MaterialDesignIcons {
        if isHome {
            return .homeIcon
        }
        guard let iconName, !iconName.isEmpty else { return .viewDashboardIcon }
        return MaterialDesignIcons(serversideValueNamed: iconName, fallback: .viewDashboardIcon)
    }
}
