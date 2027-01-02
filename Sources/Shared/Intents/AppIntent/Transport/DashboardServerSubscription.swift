import Foundation

/// What the native dashboards follow on a server for as long as they are shown, each by its
/// WebSocket name. Unlike a ``DashboardServerCommand``, a subscription keeps answering: it is a
/// stream rather than a request, so it is not something an App Intent can carry.
public enum DashboardServerSubscription: String, CaseIterable, Sendable {
    /// What the frontend saved for the user under a key, again whenever it changes.
    case frontendSystemData = "frontend/subscribe_system_data"
    /// What the frontend saved for the user alone, such as the order of their sidebar.
    case frontendUserData = "frontend/subscribe_user_data"
    /// The config flows in progress, which is where a discovered device waits to be set up.
    case configFlows = "config_entries/flow/subscribe"
    /// A weather entity's forecast, which the server only gives to a subscription.
    case weatherForecast = "weather/subscribe_forecast"
    /// The server's notifications to its users: what is there, then every one added, changed
    /// or dismissed.
    case persistentNotifications = "persistent_notification/subscribe"
    /// A to-do list's items: all of them, then again whenever one changes.
    case todoItems = "todo/item/subscribe"
    /// A calendar's events over a stretch: all of them, then again whenever they change.
    case calendarEvents = "calendar/event/subscribe"
    /// A template rendered: what it renders to, then again whenever what it reads changes.
    case renderTemplate = "render_template"
    /// A timer list's timers: all of them, then each one that is added, changes or goes.
    case timerListItems = "timer_list/item/subscribe"
    /// The events of a type the server fires, or of every type, as the developer tools listen.
    case events = "subscribe_events"
    /// How far the server's startup has come: the step it is in, the integrations set up and the
    /// ones being set up, again whenever that changes. A server from before 2026.12 refuses it.
    case bootstrapProgress = "subscribe_bootstrap_progress"
    /// What the backup manager does, step by step.
    case backupEvents = "backup/subscribe_events"
    /// The log lines an integration writes, as they come.
    case integrationLog = "system_log/subscribe_raw"
    /// What each integration says of its health: what is known at once, then each check as it ends.
    case systemHealth = "system_health/info"
    /// How busy the processor and the memory are, every few seconds.
    case systemStatus = "hardware/subscribe_system_status"
    /// What DHCP, SSDP and Zeroconf saw on the network, as it is seen.
    case dhcpDiscovery = "dhcp/subscribe_discovery"
    case ssdpDiscovery = "ssdp/subscribe_discovery"
    case zeroconfDiscovery = "zeroconf/subscribe_discovery"
    /// The triggers the integrations offer the automation editor, with their target and fields: what
    /// there is, then the descriptions that change.
    case triggerPlatforms = "trigger_platforms/subscribe"
    /// The conditions the integrations offer the automation editor.
    case conditionPlatforms = "condition_platforms/subscribe"
    /// Each time a trigger fires, for as long as an editor shows it.
    case trigger = "subscribe_trigger"
    /// Whether a condition holds, each time that changes.
    case condition = "subscribe_condition"
    /// A run of an Assist pipeline from text: what the run says of itself as it goes, until it ends.
    /// Subscribing is what starts the run, and the sentence is acted on.
    case assistPipelineRun = "assist_pipeline/run"
    /// Signing in to Home Assistant Cloud and out of it, as it happens: here, in a browser, or on its own once
    /// a new account's address is confirmed.
    case cloudEvents = "cloud/subscribe_events"
    /// The Zigbee panel: devices let in for a while, with what the coordinator logs meanwhile, and a device
    /// configured again. Subscribing is what starts either.
    case zhaPermitJoin = "zha/devices/permit"
    case zhaReconfigure = "zha/devices/reconfigure"
    /// The Z-Wave panel: a device included, excluded or removed as failed, a node interviewed again and the
    /// adapter's memory read or written (subscribing is what starts each of those), and what is only
    /// followed: new devices, a node's status, parameters and statistics, the routes being rebuilt, the
    /// controller's statistics, the secure inclusion's questions, a firmware update and the driver's log.
    case zwaveAddNode = "zwave_js/add_node"
    case zwaveRemoveNode = "zwave_js/remove_node"
    case zwaveRemoveFailedNode = "zwave_js/remove_failed_node"
    case zwaveRefreshNodeInfo = "zwave_js/refresh_node_info"
    case zwaveBackupNVM = "zwave_js/backup_nvm"
    case zwaveRestoreNVM = "zwave_js/restore_nvm"
    case zwaveNewDevices = "zwave_js/subscribe_new_devices"
    case zwaveNodeStatus = "zwave_js/subscribe_node_status"
    case zwaveConfigParameterUpdates = "zwave_js/subscribe_config_parameter_updates"
    case zwaveRebuildRoutesProgress = "zwave_js/subscribe_rebuild_routes_progress"
    case zwaveControllerStatistics = "zwave_js/subscribe_controller_statistics"
    case zwaveNodeStatistics = "zwave_js/subscribe_node_statistics"
    case zwaveS2Inclusion = "zwave_js/subscribe_s2_inclusion"
    case zwaveFirmwareUpdateStatus = "zwave_js/subscribe_firmware_update_status"
    case zwaveLogUpdates = "zwave_js/subscribe_log_updates"
    /// The Matter network's topology, again whenever it changes.
    case matterNetworkTopology = "matter/subscribe_network_topology"
    /// The Thread border routers found on the network, as they come and go.
    case threadRouters = "thread/discover_routers"
    /// What the Bluetooth adapters hear and how they are doing.
    case bluetoothAdvertisements = "bluetooth/subscribe_advertisements"
    case bluetoothScannerDetails = "bluetooth/subscribe_scanner_details"
    case bluetoothConnectionAllocations = "bluetooth/subscribe_connection_allocations"
    case bluetoothScannerState = "bluetooth/subscribe_scanner_state"
    /// The packets of an MQTT topic, as the panel listens to it.
    case mqttTopic = "mqtt/subscribe"
    /// The LoRaWAN connections and the devices heard over them, all of them again whenever one changes.
    case lorawanDevices = "lorawan/devices/subscribe"
    /// The Supervisor's events: an app that starts or stops, a job of the app manager, a store reload.
    case supervisorEvents = "supervisor/subscribe"
    /// What the Marketplace says has changed, by signal, or how far an installation has come.
    case marketplaceEvents = "marketplace/subscribe"
    /// The integrations' entries: what there is, then each one that is added, changes or goes.
    case configEntries = "config_entries/subscribe"

    /// The subscriptions that carry a key or a code (the codes a Z-Wave device is added with, the
    /// adapter's memory with the network's keys in it): of what they send, only the name is ever
    /// logged.
    public static let unloggedSubscriptions: Set<DashboardServerSubscription> = [.zwaveAddNode, .zwaveRestoreNVM]

    /// Whether subscribing starts something on the server (devices let in, a device included or removed, a
    /// memory read): it is then sent once, and not again when the connection comes back.
    public var startsOnServer: Bool {
        switch self {
        case .assistPipelineRun, .zhaPermitJoin, .zhaReconfigure, .zwaveAddNode, .zwaveRemoveNode,
             .zwaveRemoveFailedNode, .zwaveRefreshNodeInfo, .zwaveBackupNVM, .zwaveRestoreNVM:
            true
        default:
            false
        }
    }
}
