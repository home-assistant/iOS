import Foundation

public extension MaterialDesignIcons {
    /// The icon a configuration or the server names (`mdi:lightbulb`).
    ///
    /// - Parameter fallback: the icon to use when there is none of that name.
    convenience init(serversideValueNamed value: String, fallback: MaterialDesignIcons) {
        self.init(named: DashboardIconNames.normalize(value), fallback: fallback)
    }
}
