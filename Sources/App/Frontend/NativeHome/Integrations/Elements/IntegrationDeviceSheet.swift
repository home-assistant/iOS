import HADashboardPanelsKit

/// A dialog of an integration's that a device's page opens (`show-dialog-*` of the frontend's
/// `integration-elements`), each drawn as a sheet with a navigation stack of its own.
enum IntegrationDeviceSheet: Equatable, Identifiable {
    case zhaReconfigure(ZHADevice)
    case zwaveAddNode(entryId: String, longRangeSupported: Bool)
    case zwaveReinterview
    case zwaveRefreshValues
    case zwaveRebuildRoutes
    case zwaveStatistics
    case zwaveRemove(entryId: String)
    case zwaveHardReset(entryId: String)
    case matterOpenCommissioningWindow
    case matterManageFabrics
    case matterReinterview
    case matterPing
    case matterManageLock(entityId: String)
    case mqttDebugInfo

    var id: String {
        switch self {
        case .zhaReconfigure: "zha.reconfigure"
        case .zwaveAddNode: "zwave_js.add_node"
        case .zwaveReinterview: "zwave_js.reinterview"
        case .zwaveRefreshValues: "zwave_js.refresh_values"
        case .zwaveRebuildRoutes: "zwave_js.rebuild_routes"
        case .zwaveStatistics: "zwave_js.statistics"
        case .zwaveRemove: "zwave_js.remove"
        case .zwaveHardReset: "zwave_js.hard_reset"
        case .matterOpenCommissioningWindow: "matter.open_commissioning_window"
        case .matterManageFabrics: "matter.manage_fabrics"
        case .matterReinterview: "matter.reinterview"
        case .matterPing: "matter.ping"
        case .matterManageLock: "matter.manage_lock"
        case .mqttDebugInfo: "mqtt.debug_info"
        }
    }
}
