/// The events of the server's bus that change what the TV draws.
enum TVHomeEvent: String, CaseIterable {
    case areaRegistryUpdated = "area_registry_updated"
    case floorRegistryUpdated = "floor_registry_updated"
    case deviceRegistryUpdated = "device_registry_updated"
    case entityRegistryUpdated = "entity_registry_updated"
    /// A dashboard was added, renamed, hidden or deleted.
    case panelsUpdated = "panels_updated"
    /// A dashboard was saved.
    case dashboardUpdated = "lovelace_updated"
    case themesUpdated = "themes_updated"
    /// The server's settings changed, which it also says when it has finished starting.
    case coreConfigUpdated = "core_config_updated"

    /// What is read again when the event arrives.
    enum Effect {
        /// Everything the pages are drawn from.
        case home
        /// The user's dashboards.
        case dashboards
    }

    var effect: Effect {
        self == .dashboardUpdated ? .dashboards : .home
    }
}
