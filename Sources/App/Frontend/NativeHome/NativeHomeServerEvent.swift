import Foundation

/// The events of a server's event bus that change what the native dashboards draw.
enum NativeHomeServerEvent: String, CaseIterable {
    case areaRegistryUpdated = "area_registry_updated"
    case floorRegistryUpdated = "floor_registry_updated"
    case deviceRegistryUpdated = "device_registry_updated"
    case entityRegistryUpdated = "entity_registry_updated"
    case panelsUpdated = "panels_updated"
    /// A dashboard of the user's was saved, in the frontend or in its file.
    case dashboardUpdated = "lovelace_updated"
    case repairsUpdated = "repairs_issue_registry_updated"
    /// The server's configuration changed, which it also says when it has finished starting.
    case coreConfigUpdated = "core_config_updated"

    /// What has to be read again when the event arrives.
    enum Effect {
        /// Everything the home dashboard is generated from.
        case registries
        /// The user's dashboards that were read.
        case dashboards
        case repairs
    }

    var effect: Effect {
        switch self {
        case .areaRegistryUpdated, .floorRegistryUpdated, .deviceRegistryUpdated, .entityRegistryUpdated,
             .panelsUpdated, .coreConfigUpdated:
            return .registries
        case .dashboardUpdated:
            return .dashboards
        case .repairsUpdated:
            return .repairs
        }
    }
}
