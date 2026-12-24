/// The events of the server's bus that change what the TV draws.
enum TVHomeEvent: String, CaseIterable {
    case areaRegistryUpdated = "area_registry_updated"
    case floorRegistryUpdated = "floor_registry_updated"
    case deviceRegistryUpdated = "device_registry_updated"
    case entityRegistryUpdated = "entity_registry_updated"
    case panelsUpdated = "panels_updated"
    case dashboardUpdated = "lovelace_updated"
    case themesUpdated = "themes_updated"
}
