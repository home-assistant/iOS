import Foundation
import HADashboardPanelsKit

/// The words of the Z-Wave panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
struct DashboardZWaveJSStrings {
    // MARK: `ui.panel.config.zwave_js`

    /// `ui.panel.config.zwave_js.navigation.general`
    var navigationGeneral = "Z-Wave"
    /// `ui.panel.config.zwave_js.navigation.statistics`
    var navigationStatistics = "Statistics"
    /// `ui.panel.config.zwave_js.navigation.logs`
    var navigationLogs = "Logs"
    /// `ui.panel.config.zwave_js.navigation.visualization`
    var navigationVisualization = "Z-Wave visualization"
    /// `ui.panel.config.zwave_js.common.network`
    var commonNetwork = "Network"
    /// `ui.panel.config.zwave_js.common.node_id`
    var commonNodeId = "Device ID"
    /// `ui.panel.config.zwave_js.common.home_id`
    var commonHomeId = "Home ID"
    /// `ui.panel.config.zwave_js.common.source`
    var commonSource = "Source"
    /// `ui.panel.config.zwave_js.common.back`
    var commonBack = "Back"
    /// `ui.panel.config.zwave_js.common.add_node`
    var commonAddNode = "Add device"
    /// `ui.panel.config.zwave_js.common.remove_node`
    var commonRemoveNode = "Remove foreign device"
    /// `ui.panel.config.zwave_js.common.remove_a_node`
    var commonRemoveANode = "Remove a device"
    /// `ui.panel.config.zwave_js.common.rebuild_network_routes`
    var commonRebuildNetworkRoutes = "Discover and assign new routes"
    /// `ui.panel.config.zwave_js.common.in_progress_inclusion_exclusion`
    var commonInProgressInclusionExclusion = "Z-Wave is searching for devices"
    /// `ui.panel.config.zwave_js.common.cancel_inclusion_exclusion`
    var commonCancelInclusionExclusion = "Stop searching"
    /// `ui.panel.config.zwave_js.dashboard.network_card_title`
    var dashboardNetworkCardTitle = "My network"
    /// `ui.panel.config.zwave_js.dashboard.show_map`
    var dashboardShowMap = "Show map"
    /// `ui.panel.config.zwave_js.dashboard.options_title`
    var dashboardOptionsTitle = "Options"
    /// `ui.panel.config.zwave_js.dashboard.options_description`
    var dashboardOptionsDescription = "Manage network routes and remove devices"
    /// `ui.panel.config.zwave_js.dashboard.network_info_title`
    var dashboardNetworkInfoTitle = "Network information"
    /// `ui.panel.config.zwave_js.dashboard.network_info_description`
    var dashboardNetworkInfoDescription = "View driver, server, home ID, and RF region details"
    /// `ui.panel.config.zwave_js.dashboard.visualization_description`
    var dashboardVisualizationDescription = "Visualize the network topology and device connections"
    /// `ui.panel.config.zwave_js.dashboard.statistics_description`
    var dashboardStatisticsDescription = "View adapter and network communication statistics"
    /// `ui.panel.config.zwave_js.dashboard.logs_description`
    var dashboardLogsDescription = "View and download Z-Wave logs"
    /// `ui.panel.config.zwave_js.dashboard.analytics_title`
    var dashboardAnalyticsTitle = "Analytics"
    /// `ui.panel.config.zwave_js.dashboard.analytics_description`
    var dashboardAnalyticsDescription = "Share anonymized telemetry and statistics with Z-Wave JS"
    /// `ui.panel.config.zwave_js.dashboard.analytics_on`
    var dashboardAnalyticsOn = "On"
    /// `ui.panel.config.zwave_js.dashboard.analytics_off`
    var dashboardAnalyticsOff = "Off"
    /// `ui.panel.config.zwave_js.dashboard.driver_version`
    var dashboardDriverVersion = "Driver version"
    /// `ui.panel.config.zwave_js.dashboard.server_version`
    var dashboardServerVersion = "Server version"
    /// `ui.panel.config.zwave_js.dashboard.home_id`
    var dashboardHomeId = "Home ID"
    /// `ui.panel.config.zwave_js.dashboard.rf_region`
    var dashboardRfRegion = "RF region"
    /// `ui.panel.config.zwave_js.dashboard.server_url`
    var dashboardServerUrl = "Server URL"
    /// `ui.panel.config.zwave_js.dashboard.devices`: "{count} {count, plural,\n  one {device}\n  other {devices}\n}"
    var dashboardDevices: (Int) -> String = { count in
        "\(count) \(count == 1 ? "device" : "devices")"
    }

    /// `ui.panel.config.zwave_js.dashboard.device_count`: "{count} {count, plural,\n  one {device}\n  other
    /// {devices}\n}"
    var dashboardDeviceCount: (Int) -> String = { count in
        "\(count) \(count == 1 ? "device" : "devices")"
    }

    /// `ui.panel.config.zwave_js.dashboard.entity_count`: "{count} {count, plural,\n  one {entity}\n  other
    /// {entities}\n}"
    var dashboardEntityCount: (Int) -> String = { count in
        "\(count) \(count == 1 ? "entity" : "entities")"
    }

    /// `ui.panel.config.zwave_js.dashboard.provisioned_devices`
    var dashboardProvisionedDevices = "Provisioned devices"
    /// `ui.panel.config.zwave_js.dashboard.provisioned_count`
    var dashboardProvisionedCount: (Int) -> String = { count in
        "\(count) \(count == 1 ? "provisioned device" : "provisioned devices")"
    }

    /// `ui.panel.config.zwave_js.dashboard.not_included`: "{count} not included"
    var dashboardNotIncluded: (Int) -> String = { count in
        "\(count) not included"
    }

    /// `ui.panel.config.zwave_js.dashboard.not_ready`: "{count} not ready"
    var dashboardNotReady: (Int) -> String = { count in
        "\(count) not ready"
    }

    /// `ui.panel.config.zwave_js.dashboard.devices_offline`: "{count} offline"
    var dashboardDevicesOffline: (Int) -> String = { count in
        "\(count) offline"
    }

    /// `ui.panel.config.zwave_js.dashboard.rebuild_routes_description`
    var dashboardRebuildRoutesDescription =
        "Rebuilding routes creates heavy traffic and may degrade performance for minutes to hours"
    /// `ui.panel.config.zwave_js.dashboard.rebuild_routes_action`
    var dashboardRebuildRoutesAction = "Rebuild"
    /// `ui.panel.config.zwave_js.dashboard.remove_node_description`
    var dashboardRemoveNodeDescription =
        "Useful when a device is stuck in another network and must be excluded before it can be included again"
    /// `ui.panel.config.zwave_js.dashboard.remove_node_action`
    var dashboardRemoveNodeAction = "Remove"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.title`
    var dashboardNvmBackupTitle = "Backup and restore"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.download_backup`
    var dashboardNvmBackupDownloadBackup = "Download backup"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.download_backup_description`
    var dashboardNvmBackupDownloadBackupDescription = "Create and download a backup of your Z-Wave adapter"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.download_action`
    var dashboardNvmBackupDownloadAction = "Download"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.restore_backup`
    var dashboardNvmBackupRestoreBackup = "Restore from backup"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.restore_backup_description`
    var dashboardNvmBackupRestoreBackupDescription =
        "Restore a previously downloaded backup to your Z-Wave adapter"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.restore_action`
    var dashboardNvmBackupRestoreAction = "Restore"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.backup_failed`
    var dashboardNvmBackupBackupFailed = "Failed to download backup"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.restore_complete`
    var dashboardNvmBackupRestoreComplete = "Backup restored"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.restore_failed`
    var dashboardNvmBackupRestoreFailed = "Failed to restore backup"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.creating`
    var dashboardNvmBackupCreating = "Creating backup"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.restoring`
    var dashboardNvmBackupRestoring = "Restoring backup"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.migrate`
    var dashboardNvmBackupMigrate = "Migrate adapter"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.migrate_description`
    var dashboardNvmBackupMigrateDescription = "Move your Z-Wave network to a different adapter"
    /// `ui.panel.config.zwave_js.dashboard.nvm_backup.migrate_action`
    var dashboardNvmBackupMigrateAction = "Migrate"
    /// `ui.panel.config.zwave_js.dashboard.data_collection.title`
    var dashboardDataCollectionTitle = "Z-Wave JS analytics"
    /// `ui.panel.config.zwave_js.dashboard.data_collection.info`
    var dashboardDataCollectionInfo: (String) -> String = { documentationLink in
        "Enable the reporting of anonymized telemetry and statistics to the Z-Wave JS organization. "
            + "This data will be used to focus development efforts and improve the user experience. Information "
            + "about the data that is collected and how it is used, including an example of the data collected, "
            + "can be found in the \(documentationLink)."
    }

    /// `ui.panel.config.zwave_js.dashboard.data_collection.documentation_link`
    var dashboardDataCollectionDocumentationLink = "Z-Wave JS data collection documentation"
    /// `ui.panel.config.zwave_js.dashboard.data_collection.toggle_title`
    var dashboardDataCollectionToggleTitle = "Data reporting"
    /// `ui.panel.config.zwave_js.dashboard.data_collection.toggle_description`
    var dashboardDataCollectionToggleDescription = "Share anonymized telemetry and statistics with Z-Wave JS"
    /// `ui.panel.config.zwave_js.dashboard.statistics.title`
    var dashboardStatisticsTitle = "Adapter statistics"
    /// `ui.panel.config.zwave_js.dashboard.statistics.messages_tx.label`
    var dashboardStatisticsMessagesTxLabel = "Messages TX"
    /// `ui.panel.config.zwave_js.dashboard.statistics.messages_tx.tooltip`
    var dashboardStatisticsMessagesTxTooltip = "Number of messages successfully sent to the adapter"
    /// `ui.panel.config.zwave_js.dashboard.statistics.messages_rx.label`
    var dashboardStatisticsMessagesRxLabel = "Messages RX"
    /// `ui.panel.config.zwave_js.dashboard.statistics.messages_rx.tooltip`
    var dashboardStatisticsMessagesRxTooltip = "Number of messages successfully received by the adapter"
    /// `ui.panel.config.zwave_js.dashboard.statistics.messages_dropped_tx.label`
    var dashboardStatisticsMessagesDroppedTxLabel = "Dropped messages TX"
    /// `ui.panel.config.zwave_js.dashboard.statistics.messages_dropped_tx.tooltip`
    var dashboardStatisticsMessagesDroppedTxTooltip =
        "Number of messages from the adapter that were dropped by the host"
    /// `ui.panel.config.zwave_js.dashboard.statistics.messages_dropped_rx.label`
    var dashboardStatisticsMessagesDroppedRxLabel = "Dropped messages RX"
    /// `ui.panel.config.zwave_js.dashboard.statistics.messages_dropped_rx.tooltip`
    var dashboardStatisticsMessagesDroppedRxTooltip =
        "Number of outgoing messages that were dropped because they could not be sent"
    /// `ui.panel.config.zwave_js.dashboard.statistics.nak.label`
    var dashboardStatisticsNakLabel = "NAK"
    /// `ui.panel.config.zwave_js.dashboard.statistics.nak.tooltip`
    var dashboardStatisticsNakTooltip = "Number of messages that the adapter did not accept"
    /// `ui.panel.config.zwave_js.dashboard.statistics.can.label`
    var dashboardStatisticsCanLabel = "CAN"
    /// `ui.panel.config.zwave_js.dashboard.statistics.can.tooltip`
    var dashboardStatisticsCanTooltip = "Number of collisions while sending a message to the adapter"
    /// `ui.panel.config.zwave_js.dashboard.statistics.timeout_ack.label`
    var dashboardStatisticsTimeoutAckLabel = "Timeout ACK"
    /// `ui.panel.config.zwave_js.dashboard.statistics.timeout_ack.tooltip`
    var dashboardStatisticsTimeoutAckTooltip =
        "Number of transmission attempts where an ACK was missing from the adapter"
    /// `ui.panel.config.zwave_js.dashboard.statistics.timeout_response.label`
    var dashboardStatisticsTimeoutResponseLabel = "Timeout response"
    /// `ui.panel.config.zwave_js.dashboard.statistics.timeout_response.tooltip`
    var dashboardStatisticsTimeoutResponseTooltip =
        "Number of transmission attempts where the adapter response did not come in time"
    /// `ui.panel.config.zwave_js.dashboard.statistics.timeout_callback.label`
    var dashboardStatisticsTimeoutCallbackLabel = "Timeout callback"
    /// `ui.panel.config.zwave_js.dashboard.statistics.timeout_callback.tooltip`
    var dashboardStatisticsTimeoutCallbackTooltip =
        "Number of transmission attempts where the adapter callback did not come in time"
    /// `ui.panel.config.zwave_js.device_info.zwave_info`
    var deviceInfoZwaveInfo = "Z-Wave info"
    /// `ui.panel.config.zwave_js.device_info.node_id`
    var deviceInfoNodeId = "ID"
    /// `ui.panel.config.zwave_js.device_info.node_ready`
    var deviceInfoNodeReady = "Ready"
    /// `ui.panel.config.zwave_js.device_info.device_config`
    var deviceInfoDeviceConfig = "Configure"
    /// `ui.panel.config.zwave_js.device_info.reinterview_device`
    var deviceInfoReinterviewDevice = "Re-interview"
    /// `ui.panel.config.zwave_js.device_info.refresh_values`
    var deviceInfoRefreshValues = "Refresh values"
    /// `ui.panel.config.zwave_js.device_info.rebuild_routes`
    var deviceInfoRebuildRoutes = "Rebuild routes"
    /// `ui.panel.config.zwave_js.device_info.update_firmware`
    var deviceInfoUpdateFirmware = "Update"
    /// `ui.panel.config.zwave_js.device_info.highest_security`
    var deviceInfoHighestSecurity = "Highest security"
    /// `ui.panel.config.zwave_js.device_info.hard_reset_controller`
    var deviceInfoHardResetController = "Factory reset"
    /// `ui.panel.config.zwave_js.device_info.unknown`
    var deviceInfoUnknown = "Unknown"
    /// `ui.panel.config.zwave_js.device_info.zwave_plus`
    var deviceInfoZwavePlus = "Z-Wave Plus"
    /// `ui.panel.config.zwave_js.device_info.zwave_plus_version`: "Version {version}"
    var deviceInfoZwavePlusVersion: (String) -> String = { version in
        "Version \(version)"
    }

    /// `ui.panel.config.zwave_js.device_info.node_statistics`
    var deviceInfoNodeStatistics = "Statistics"
    /// `ui.panel.config.zwave_js.device_info.custom_device_config`
    var deviceInfoCustomDeviceConfig =
        "This device is using a custom device config file not provided by Z-Wave JS. If you want "
            + "to use the default device config provided by Z-Wave JS, you must remove the custom device "
            + "config file from the folder that Z-Wave JS is reading from."
    /// `ui.panel.config.zwave_js.rf_regions.europe`
    var rfRegionsEurope = "Europe"
    /// `ui.panel.config.zwave_js.rf_regions.usa`
    var rfRegionsUsa = "USA"
    /// `ui.panel.config.zwave_js.rf_regions.australia_new_zealand`
    var rfRegionsAustraliaNewZealand = "Australia/New Zealand"
    /// `ui.panel.config.zwave_js.rf_regions.hong_kong`
    var rfRegionsHongKong = "Hong Kong"
    /// `ui.panel.config.zwave_js.rf_regions.india`
    var rfRegionsIndia = "India"
    /// `ui.panel.config.zwave_js.rf_regions.israel`
    var rfRegionsIsrael = "Israel"
    /// `ui.panel.config.zwave_js.rf_regions.russia`
    var rfRegionsRussia = "Russia"
    /// `ui.panel.config.zwave_js.rf_regions.china`
    var rfRegionsChina = "China"
    /// `ui.panel.config.zwave_js.rf_regions.usa_long_range`
    var rfRegionsUsaLongRange = "USA (Long Range)"
    /// `ui.panel.config.zwave_js.rf_regions.europe_long_range`
    var rfRegionsEuropeLongRange = "Europe (Long Range)"
    /// `ui.panel.config.zwave_js.rf_regions.japan`
    var rfRegionsJapan = "Japan"
    /// `ui.panel.config.zwave_js.rf_regions.korea`
    var rfRegionsKorea = "Korea"
    /// `ui.panel.config.zwave_js.rf_regions.unknown`
    var rfRegionsUnknown = "Unknown"
    /// `ui.panel.config.zwave_js.rf_regions.default_eu`
    var rfRegionsDefaultEu = "Default (Europe)"
    /// `ui.panel.config.zwave_js.hard_reset_controller.NotStarted.title`
    var hardResetControllerNotStartedTitle = "Reset adapter to factory settings"
    /// `ui.panel.config.zwave_js.hard_reset_controller.NotStarted.body`
    var hardResetControllerNotStartedBody =
        "If you decide to move forward, you will reset your adapter to factory settings. As a result, "
            + "the adapter will forget all devices it is paired with and all Z-Wave devices for this network "
            + "will be removed from Home Assistant. If there are any devices still paired with the adapter "
            + "when it is reset, they will have to go through the exclusion process before they can be "
            + "re-paired. Would you like to continue?"
    /// `ui.panel.config.zwave_js.hard_reset_controller.InProgress.title`
    var hardResetControllerInProgressTitle = "Resetting adapter"
    /// `ui.panel.config.zwave_js.hard_reset_controller.InProgress.body`
    var hardResetControllerInProgressBody =
        "Your adapter is being reset and restarted. Wait until the process is complete before closing this dialog"
    /// `ui.panel.config.zwave_js.hard_reset_controller.Done.title`
    var hardResetControllerDoneTitle = "Adapter reset complete"
    /// `ui.panel.config.zwave_js.hard_reset_controller.Done.body`
    var hardResetControllerDoneBody =
        "Your adapter has been reset to factory settings and has been restarted! You can now close this dialog."
    /// `ui.panel.config.zwave_js.hard_reset_controller.confirmation`
    var hardResetControllerConfirmation =
        "This action cannot be undone unless you have a backup from your adapter."
    /// `ui.panel.config.zwave_js.node_statistics.title`
    var nodeStatisticsTitle = "Device statistics"
    /// `ui.panel.config.zwave_js.node_statistics.commands_tx.label`
    var nodeStatisticsCommandsTxLabel = "Commands TX"
    /// `ui.panel.config.zwave_js.node_statistics.commands_tx.tooltip`
    var nodeStatisticsCommandsTxTooltip = "# of commands successfully sent to the node"
    /// `ui.panel.config.zwave_js.node_statistics.commands_rx.label`
    var nodeStatisticsCommandsRxLabel = "Commands RX"
    /// `ui.panel.config.zwave_js.node_statistics.commands_rx.tooltip`
    var nodeStatisticsCommandsRxTooltip =
        "# of commands received from the node, including responses to sent commands"
    /// `ui.panel.config.zwave_js.node_statistics.commands_dropped_tx.label`
    var nodeStatisticsCommandsDroppedTxLabel = "Commands dropped TX"
    /// `ui.panel.config.zwave_js.node_statistics.commands_dropped_tx.tooltip`
    var nodeStatisticsCommandsDroppedTxTooltip =
        "# of outgoing commands that were dropped because they could not be sent"
    /// `ui.panel.config.zwave_js.node_statistics.commands_dropped_rx.label`
    var nodeStatisticsCommandsDroppedRxLabel = "Commands dropped RX"
    /// `ui.panel.config.zwave_js.node_statistics.commands_dropped_rx.tooltip`
    var nodeStatisticsCommandsDroppedRxTooltip = "# of commands from the node that were dropped by the host"
    /// `ui.panel.config.zwave_js.node_statistics.timeout_response.label`
    var nodeStatisticsTimeoutResponseLabel = "Timeout response"
    /// `ui.panel.config.zwave_js.node_statistics.timeout_response.tooltip`
    var nodeStatisticsTimeoutResponseTooltip =
        "# of Get-type commands where the node's response did not come in time"
    /// `ui.panel.config.zwave_js.node_statistics.rtt.label`
    var nodeStatisticsRttLabel = "RTT"
    /// `ui.panel.config.zwave_js.node_statistics.rtt.tooltip`
    var nodeStatisticsRttTooltip = "Average round-trip-time in ms of commands to this node"
    /// `ui.panel.config.zwave_js.node_statistics.rssi.label`
    var nodeStatisticsRssiLabel = "RSSI"
    /// `ui.panel.config.zwave_js.node_statistics.rssi.tooltip`
    var nodeStatisticsRssiTooltip = "Average RSSI in dBm of frames received by this node"
    /// `ui.panel.config.zwave_js.node_statistics.lwr`
    var nodeStatisticsLwr = "Last working route"
    /// `ui.panel.config.zwave_js.node_statistics.nlwr`
    var nodeStatisticsNlwr = "Next to last working route"
    /// `ui.panel.config.zwave_js.route_statistics.protocol.label`
    var routeStatisticsProtocolLabel = "Protocol"
    /// `ui.panel.config.zwave_js.route_statistics.protocol.tooltip`
    var routeStatisticsProtocolTooltip = "The protocol for this route"
    /// `ui.panel.config.zwave_js.route_statistics.protocol.protocol_data_rate.ZWave_9k6`
    var routeStatisticsProtocolProtocolDataRateZWave9k6 = "Z-Wave"
    /// `ui.panel.config.zwave_js.route_statistics.protocol.protocol_data_rate.ZWave_40k`
    var routeStatisticsProtocolProtocolDataRateZWave40k = "Z-Wave"
    /// `ui.panel.config.zwave_js.route_statistics.protocol.protocol_data_rate.ZWave_100k`
    var routeStatisticsProtocolProtocolDataRateZWave100k = "Z-Wave"
    /// `ui.panel.config.zwave_js.route_statistics.protocol.protocol_data_rate.LongRange_100k`
    var routeStatisticsProtocolProtocolDataRateLongRange100k = "Z-Wave long range"
    /// `ui.panel.config.zwave_js.route_statistics.data_rate.label`
    var routeStatisticsDataRateLabel = "Data rate"
    /// `ui.panel.config.zwave_js.route_statistics.data_rate.tooltip`
    var routeStatisticsDataRateTooltip = "The used data rate for this route"
    /// `ui.panel.config.zwave_js.route_statistics.data_rate.protocol_data_rate.ZWave_9k6`
    var routeStatisticsDataRateProtocolDataRateZWave9k6 = "9.6 kbps"
    /// `ui.panel.config.zwave_js.route_statistics.data_rate.protocol_data_rate.ZWave_40k`
    var routeStatisticsDataRateProtocolDataRateZWave40k = "40 kbps"
    /// `ui.panel.config.zwave_js.route_statistics.data_rate.protocol_data_rate.ZWave_100k`
    var routeStatisticsDataRateProtocolDataRateZWave100k = "100 kbps"
    /// `ui.panel.config.zwave_js.route_statistics.data_rate.protocol_data_rate.LongRange_100k`
    var routeStatisticsDataRateProtocolDataRateLongRange100k = "100 kbps"
    /// `ui.panel.config.zwave_js.route_statistics.repeaters.label`
    var routeStatisticsRepeatersLabel = "Repeaters + RSSI"
    /// `ui.panel.config.zwave_js.route_statistics.repeaters.tooltip`
    var routeStatisticsRepeatersTooltip = "Which nodes are repeaters for this route and their RSSI"
    /// `ui.panel.config.zwave_js.route_statistics.repeaters.repeaters`
    var routeStatisticsRepeatersRepeaters = "Repeater device"
    /// `ui.panel.config.zwave_js.route_statistics.repeaters.rssi`
    var routeStatisticsRepeatersRssi = "RSSI"
    /// `ui.panel.config.zwave_js.route_statistics.repeaters.direct`
    var routeStatisticsRepeatersDirect = "None, direct connection"
    /// `ui.panel.config.zwave_js.route_statistics.rssi.label`
    var routeStatisticsRssiLabel = "RSSI"
    /// `ui.panel.config.zwave_js.route_statistics.rssi.tooltip`
    var routeStatisticsRssiTooltip = "The RSSI of the ACK frame received by the adapter"
    /// `ui.panel.config.zwave_js.route_statistics.route_failed_between.label`
    var routeStatisticsRouteFailedBetweenLabel = "Route failed between"
    /// `ui.panel.config.zwave_js.route_statistics.route_failed_between.tooltip`
    var routeStatisticsRouteFailedBetweenTooltip =
        "The nodes between which the transmission failed most recently"
    /// `ui.panel.config.zwave_js.route_statistics.route_failed_between.not_applicable`
    var routeStatisticsRouteFailedBetweenNotApplicable = "N/A"
    /// `ui.panel.config.zwave_js.rssi.unit`
    var rssiUnit = "dBm"
    /// `ui.panel.config.zwave_js.rssi.rssi_error.NotAvailable`
    var rssiRssiErrorNotAvailable = "Not available"
    /// `ui.panel.config.zwave_js.rssi.rssi_error.ReceiverSaturated`
    var rssiRssiErrorReceiverSaturated = "Receiver saturated"
    /// `ui.panel.config.zwave_js.rssi.rssi_error.NoSignalDetected`
    var rssiRssiErrorNoSignalDetected = "No signal detected"
    /// `ui.panel.config.zwave_js.node_config.header`
    var nodeConfigHeader = "Z-Wave device configuration"
    /// `ui.panel.config.zwave_js.node_config.introduction`
    var nodeConfigIntroduction =
        "Manage and adjust device-specific configuration parameters for the selected device"
    /// `ui.panel.config.zwave_js.node_config.attribution`
    var nodeConfigAttribution: (String) -> String = { deviceDatabase in
        "Device configuration parameters and descriptions are provided by the \(deviceDatabase)"
    }

    /// `ui.panel.config.zwave_js.node_config.endpoint`: "Endpoint {endpoint}"
    var nodeConfigEndpoint: (String) -> String = { endpoint in
        "Endpoint \(endpoint)"
    }

    /// `ui.panel.config.zwave_js.node_config.zwave_js_device_database`
    var nodeConfigZwaveJsDeviceDatabase = "Z-Wave JS device database"
    /// `ui.panel.config.zwave_js.node_config.battery_device_notice`
    var nodeConfigBatteryDeviceNotice =
        "Battery devices must be awake to update their config. Please refer to your device manual "
            + "for instructions on how to wake the device."
    /// `ui.panel.config.zwave_js.node_config.parameter_is_read_only`
    var nodeConfigParameterIsReadOnly = "This parameter is read-only."
    /// `ui.panel.config.zwave_js.node_config.between_min_max`: "Between {min} and {max}"
    var nodeConfigBetweenMinMax: (String, String) -> String = { min, max in
        "Between \(min) and \(max)"
    }

    /// `ui.panel.config.zwave_js.node_config.error_not_in_range`: "Value must be between {min} and {max}"
    var nodeConfigErrorNotInRange: (String, String) -> String = { min, max in
        "Value must be between \(min) and \(max)"
    }

    /// `ui.panel.config.zwave_js.node_config.error_not_numeric`
    var nodeConfigErrorNotNumeric = "Value must be a number"
    /// `ui.panel.config.zwave_js.node_config.error_required`: "{entity} is required"
    var nodeConfigErrorRequired: (String) -> String = { entity in
        "\(entity) is required"
    }

    /// `ui.panel.config.zwave_js.node_config.error_device_not_found`
    var nodeConfigErrorDeviceNotFound = "Device not found"
    /// `ui.panel.config.zwave_js.node_config.set_param_accepted`
    var nodeConfigSetParamAccepted = "The parameter has been updated."
    /// `ui.panel.config.zwave_js.node_config.set_param_queued`
    var nodeConfigSetParamQueued =
        "The parameter change has been queued, and will be updated when the device wakes up."
    /// `ui.panel.config.zwave_js.node_config.set_param_error`
    var nodeConfigSetParamError = "An error occurred."
    /// `ui.panel.config.zwave_js.node_config.parameter`
    var nodeConfigParameter = "Parameter"
    /// `ui.panel.config.zwave_js.node_config.bitmask`
    var nodeConfigBitmask = "Bitmask"
    /// `ui.panel.config.zwave_js.node_config.size`
    var nodeConfigSize = "Size"
    /// `ui.panel.config.zwave_js.node_config.value`
    var nodeConfigValue = "Value"
    /// `ui.panel.config.zwave_js.node_config.format`
    var nodeConfigFormat = "Format"
    /// `ui.panel.config.zwave_js.node_config.custom_config`
    var nodeConfigCustomConfig = "Custom configuration"
    /// `ui.panel.config.zwave_js.node_config.custom_config_description`
    var nodeConfigCustomConfigDescription =
        "You can use this section to get/set custom configuration parameters for your device. This "
            + "is useful when working with devices that are not fully supported."
    /// `ui.panel.config.zwave_js.node_config.get_value`
    var nodeConfigGetValue = "Get value"
    /// `ui.panel.config.zwave_js.node_config.set_value`
    var nodeConfigSetValue = "Set value"
    /// `ui.panel.config.zwave_js.node_config.signed`
    var nodeConfigSigned = "Signed"
    /// `ui.panel.config.zwave_js.node_config.unsigned`
    var nodeConfigUnsigned = "Unsigned"
    /// `ui.panel.config.zwave_js.node_config.enumerated`
    var nodeConfigEnumerated = "Enumerated"
    /// `ui.panel.config.zwave_js.node_config.bitfield`
    var nodeConfigBitfield = "Bitfield"
    /// `ui.panel.config.zwave_js.node_config.reset_to_default.button_label`
    var nodeConfigResetToDefaultButtonLabel = "Reset to default configuration"
    /// `ui.panel.config.zwave_js.node_config.reset_to_default.dialog.title`
    var nodeConfigResetToDefaultDialogTitle = "Reset to default"
    /// `ui.panel.config.zwave_js.node_config.reset_to_default.dialog.text`
    var nodeConfigResetToDefaultDialogText = "All device parameters will be reset to their default values."
    /// `ui.panel.config.zwave_js.node_config.reset_to_default.dialog.text_loading`
    var nodeConfigResetToDefaultDialogTextLoading = "Resetting in progress…"
    /// `ui.panel.config.zwave_js.node_config.reset_to_default.dialog.text_success`
    var nodeConfigResetToDefaultDialogTextSuccess =
        "The device configuration has been reset to its default values."
    /// `ui.panel.config.zwave_js.node_config.reset_to_default.dialog.text_error`
    var nodeConfigResetToDefaultDialogTextError =
        "Something went wrong while resetting the device to its default values. Please check your logs!"
    /// `ui.panel.config.zwave_js.node_config.reset_to_default.dialog.reset`
    var nodeConfigResetToDefaultDialogReset = "Reset"
    /// `ui.panel.config.zwave_js.node_config.reset_to_default.dialog.cancel`
    var nodeConfigResetToDefaultDialogCancel = "Cancel"
    /// `ui.panel.config.zwave_js.node_config.default`
    var nodeConfigDefault = "Default"
    /// `ui.panel.config.zwave_js.network_status.online`
    var networkStatusOnline = "Online"
    /// `ui.panel.config.zwave_js.network_status.offline`
    var networkStatusOffline = "Offline"
    /// `ui.panel.config.zwave_js.network_status.online_named`: "{name} online"
    var networkStatusOnlineNamed: (String) -> String = { name in
        "\(name) online"
    }

    /// `ui.panel.config.zwave_js.network_status.offline_named`: "{name} offline"
    var networkStatusOfflineNamed: (String) -> String = { name in
        "\(name) offline"
    }

    /// `ui.panel.config.zwave_js.add_node.title`
    var addNodeTitle = "Add a Z-Wave device"
    /// `ui.panel.config.zwave_js.add_node.searching_devices`
    var addNodeSearchingDevices = "Searching for devices"
    /// `ui.panel.config.zwave_js.add_node.follow_device_instructions`
    var addNodeFollowDeviceInstructions =
        "Follow the directions provided with your device to put it into pairing mode (sometimes called "
            + "\"inclusion mode\")"
    /// `ui.panel.config.zwave_js.add_node.security_options`
    var addNodeSecurityOptions = "Security options"
    /// `ui.panel.config.zwave_js.add_node.choose_inclusion_strategy`
    var addNodeChooseInclusionStrategy = "How do you want to add your device"
    /// `ui.panel.config.zwave_js.add_node.add_device_failed`
    var addNodeAddDeviceFailed = "Add device failed"
    /// `ui.panel.config.zwave_js.add_node.inclusion_failed`
    var addNodeInclusionFailed = "The device could not be added."
    /// `ui.panel.config.zwave_js.add_node.getting_device_information`
    var addNodeGettingDeviceInformation = "Getting device information"
    /// `ui.panel.config.zwave_js.add_node.saving_device`
    var addNodeSavingDevice = "Saving device"
    /// `ui.panel.config.zwave_js.add_node.check_logs`
    var addNodeCheckLogs = "Please check the logs for more information."
    /// `ui.panel.config.zwave_js.add_node.timeout_error`
    var addNodeTimeoutError: (String) -> String = { minutes in
        "No device found after \(minutes) minutes. Please check the device and try again."
    }

    /// `ui.panel.config.zwave_js.add_node.select_method.qr_code_webcam`
    var addNodeSelectMethodQrCodeWebcam = "Scan QR code using webcam"
    /// `ui.panel.config.zwave_js.add_node.select_method.qr_code_webcam_description`
    var addNodeSelectMethodQrCodeWebcamDescription = "Find and scan the code on your device."
    /// `ui.panel.config.zwave_js.add_node.select_method.qr_code_manual`
    var addNodeSelectMethodQrCodeManual = "Enter QR code manually"
    /// `ui.panel.config.zwave_js.add_node.select_method.qr_code_manual_description`
    var addNodeSelectMethodQrCodeManualDescription =
        "You can scan the QR code with another QR scanner and paste the code."
    /// `ui.panel.config.zwave_js.add_node.select_method.search_device`
    var addNodeSelectMethodSearchDevice = "Search for device"
    /// `ui.panel.config.zwave_js.add_node.select_method.search_device_description`
    var addNodeSelectMethodSearchDeviceDescription =
        "Use this option to manually include a device that does not have a SmartStart QR code."
    /// `ui.panel.config.zwave_js.add_node.qr.manual.title`
    var addNodeQrManualTitle = "Enter QR code manually"
    /// `ui.panel.config.zwave_js.add_node.qr.manual.text`
    var addNodeQrManualText = "You can scan the QR code with another QR scanner and paste the code here."
    /// `ui.panel.config.zwave_js.add_node.qr.manual.placeholder`
    var addNodeQrManualPlaceholder = "Code"
    /// `ui.panel.config.zwave_js.add_node.qr.scan_code`
    var addNodeQrScanCode = "Scan QR code"
    /// `ui.panel.config.zwave_js.add_node.qr.other_add_options`
    var addNodeQrOtherAddOptions = "Other add options"
    /// `ui.panel.config.zwave_js.add_node.qr.invalid_code`: "Invalid QR code ({code})"
    var addNodeQrInvalidCode: (String) -> String = { code in
        "Invalid QR code (\(code))"
    }

    /// `ui.panel.config.zwave_js.add_node.qr.unsupported_code`: "This QR code is not supported \"{code}\""
    var addNodeQrUnsupportedCode: (String) -> String = { code in
        "This QR code is not supported \"\(code)\""
    }

    /// `ui.panel.config.zwave_js.add_node.specific_device.title`
    var addNodeSpecificDeviceTitle = "Searching for device"
    /// `ui.panel.config.zwave_js.add_node.specific_device.turn_on_device`
    var addNodeSpecificDeviceTurnOnDevice = "Turn on the device"
    /// `ui.panel.config.zwave_js.add_node.specific_device.turn_on_device_description`
    var addNodeSpecificDeviceTurnOnDeviceDescription =
        "If your device is already turned on, you might need to turn it off and on again. Consult "
            + "your device manual if you are unsure."
    /// `ui.panel.config.zwave_js.add_node.specific_device.add_another_z_wave_device`
    var addNodeSpecificDeviceAddAnotherZWaveDevice = "Add another Z-Wave device"
    /// `ui.panel.config.zwave_js.add_node.specific_device.close_description`
    var addNodeSpecificDeviceCloseDescription =
        "Feel free to close this screen, as this process will continue in the background."
    /// `ui.panel.config.zwave_js.add_node.select_strategy.title`
    var addNodeSelectStrategyTitle = "Choose security strategy"
    /// `ui.panel.config.zwave_js.add_node.select_strategy.default_label`
    var addNodeSelectStrategyDefaultLabel = "Secure if possible"
    /// `ui.panel.config.zwave_js.add_node.select_strategy.default_description`
    var addNodeSelectStrategyDefaultDescription =
        "Requires user interaction during inclusion. Fast and secure with S2 when supported. Allows "
            + "manually selecting which security keys to grant. Fallback to legacy S0 or no encryption "
            + "when necessary."
    /// `ui.panel.config.zwave_js.add_node.select_strategy.s0_label`
    var addNodeSelectStrategyS0Label = "Legacy Secure"
    /// `ui.panel.config.zwave_js.add_node.select_strategy.s0_description`
    var addNodeSelectStrategyS0Description =
        "Uses the older S0 security that is secure, but slow due to a lot of overhead. Allows securely "
            + "including S2 capable devices which fail to be included with S2."
    /// `ui.panel.config.zwave_js.add_node.select_strategy.insecure_label`
    var addNodeSelectStrategyInsecureLabel = "Insecure"
    /// `ui.panel.config.zwave_js.add_node.select_strategy.insecure_description`
    var addNodeSelectStrategyInsecureDescription = "Do not use encryption."
    /// `ui.panel.config.zwave_js.add_node.select_strategy.inclusion_strategy`: "Inclusion strategy: {strategy}"
    var addNodeSelectStrategyInclusionStrategy: (String) -> String = { strategy in
        "Inclusion strategy: \(strategy)"
    }

    /// `ui.panel.config.zwave_js.add_node.configure_device.title`
    var addNodeConfigureDeviceTitle = "Add device"
    /// `ui.panel.config.zwave_js.add_node.configure_device.device_name`
    var addNodeConfigureDeviceDeviceName = "Name"
    /// `ui.panel.config.zwave_js.add_node.configure_device.device_area`
    var addNodeConfigureDeviceDeviceArea = "Area"
    /// `ui.panel.config.zwave_js.add_node.configure_device.choose_network_type`
    var addNodeConfigureDeviceChooseNetworkType = "Choose network type"
    /// `ui.panel.config.zwave_js.add_node.configure_device.long_range_description`
    var addNodeConfigureDeviceLongRangeDescription =
        "Direct connection to Home Assistant for extended coverage, without a mesh network."
    /// `ui.panel.config.zwave_js.add_node.configure_device.mesh_label`
    var addNodeConfigureDeviceMeshLabel = "Mesh network"
    /// `ui.panel.config.zwave_js.add_node.configure_device.mesh_description`
    var addNodeConfigureDeviceMeshDescription =
        "Devices relay signals to each other, enhancing coverage and reliability."
    /// `ui.panel.config.zwave_js.add_node.configure_device.add_device`
    var addNodeConfigureDeviceAddDevice = "Add device"
    /// `ui.panel.config.zwave_js.add_node.configure_device.save_device_failed`
    var addNodeConfigureDeviceSaveDeviceFailed = "Saving new device info failed"
    /// `ui.panel.config.zwave_js.add_node.validate_dsk_pin.title`
    var addNodeValidateDskPinTitle = "Verify key"
    /// `ui.panel.config.zwave_js.add_node.validate_dsk_pin.text`
    var addNodeValidateDskPinText = "Find the key on your device or manual and enter the 5-digit PIN."
    /// `ui.panel.config.zwave_js.add_node.validate_dsk_pin.placeholder`
    var addNodeValidateDskPinPlaceholder = "PIN"
    /// `ui.panel.config.zwave_js.add_node.added_insecure.title`
    var addNodeAddedInsecureTitle = "Device added insecurely"
    /// `ui.panel.config.zwave_js.add_node.added_insecure.text`: "The device {name} has been added to your Z-Wave
    /// network."
    var addNodeAddedInsecureText: (String) -> String = { name in
        "The device \(name) has been added to your Z-Wave network."
    }

    /// `ui.panel.config.zwave_js.add_node.added_insecure.added_insecurely_text`
    var addNodeAddedInsecureAddedInsecurelyText: (String) -> String = { deviceName in
        "\(deviceName) has been added without secure inclusion. You can still use your device."
    }

    /// `ui.panel.config.zwave_js.add_node.added_insecure.try_again_text`
    var addNodeAddedInsecureTryAgainText = "You can try again by removing the device and adding it again."
    /// `ui.panel.config.zwave_js.add_node.added_insecure.view_device`
    var addNodeAddedInsecureViewDevice = "View device"
    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.0`
    var addNodeAddedInsecureLowSecurityReason0 = "Security bootstrapping was canceled by the user."
    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.1`
    var addNodeAddedInsecureLowSecurityReason1 =
        "The required security keys were not configured in the driver."
    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.2`
    var addNodeAddedInsecureLowSecurityReason2 =
        "No Security S2 user callbacks (or provisioning info) were provided to grant security classes "
            + "and/or validate the DSK."
    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.3`
    var addNodeAddedInsecureLowSecurityReason3 =
        "An expected message was not received within the corresponding timeout."
    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.4`
    var addNodeAddedInsecureLowSecurityReason4 =
        "There was no possible match in encryption parameters between the controller and the node."
    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.5`
    var addNodeAddedInsecureLowSecurityReason5 = "Security bootstrapping was canceled by the included node."
    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.6`
    var addNodeAddedInsecureLowSecurityReason6 =
        "The PIN was incorrect, so the included node could not decode the key exchange commands."
    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.7`
    var addNodeAddedInsecureLowSecurityReason7 =
        "There was a mismatch in security keys between the controller and the node."
    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.8`
    var addNodeAddedInsecureLowSecurityReason8 =
        "The device was added with the older S0 security instead of S2, even though your network supports S2."
    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.9`
    var addNodeAddedInsecureLowSecurityReason9 = "Unknown error occurred."
    /// `ui.panel.config.zwave_js.add_node.grant_security_classes.title`
    var addNodeGrantSecurityClassesTitle = "Security classes"
    /// `ui.panel.config.zwave_js.add_node.grant_security_classes.description`
    var addNodeGrantSecurityClassesDescription = "The device has requested the following security classes"
    /// `ui.panel.config.zwave_js.provisioned.caption`
    var provisionedCaption = "Provisioned devices"
    /// `ui.panel.config.zwave_js.provisioned.name`
    var provisionedName = "Name"
    /// `ui.panel.config.zwave_js.provisioned.dsk`
    var provisionedDsk = "DSK"
    /// `ui.panel.config.zwave_js.provisioned.security_classes`
    var provisionedSecurityClasses = "Security classes"
    /// `ui.panel.config.zwave_js.provisioned.unprovision`
    var provisionedUnprovision = "Unprovision"
    /// `ui.panel.config.zwave_js.provisioned.included`
    var provisionedIncluded = "Included"
    /// `ui.panel.config.zwave_js.provisioned.not_included`
    var provisionedNotIncluded = "Not included"
    /// `ui.panel.config.zwave_js.provisioned.confirm_unprovision_title`
    var provisionedConfirmUnprovisionTitle = "Remove device?"
    /// `ui.panel.config.zwave_js.provisioned.confirm_unprovision_text`
    var provisionedConfirmUnprovisionText = "This device will be permanently removed from your Z-Wave network."
    /// `ui.panel.config.zwave_js.provisioned.confirm_unprovision_text_included`
    var provisionedConfirmUnprovisionTextIncluded =
        "This device will be permanently removed from Home Assistant and your Z-Wave network."
    /// `ui.panel.config.zwave_js.provisioned.active`
    var provisionedActive = "Active"
    /// `ui.panel.config.zwave_js.provisioned.load_failed`
    var provisionedLoadFailed = "An unknown error occurred while loading provisioned devices."
    /// `ui.panel.config.zwave_js.security_classes.None.title`
    var securityClassesNoneTitle = "None"
    /// `ui.panel.config.zwave_js.security_classes.S2_Unauthenticated.title`
    var securityClassesS2UnauthenticatedTitle = "S2 Unauthenticated"
    /// `ui.panel.config.zwave_js.security_classes.S2_Unauthenticated.description`
    var securityClassesS2UnauthenticatedDescription =
        "Like S2 Authenticated, but without verification that the correct device is included"
    /// `ui.panel.config.zwave_js.security_classes.S2_Authenticated.title`
    var securityClassesS2AuthenticatedTitle = "S2 Authenticated"
    /// `ui.panel.config.zwave_js.security_classes.S2_Authenticated.description`
    var securityClassesS2AuthenticatedDescription = "Example: Lighting, sensors and security systems"
    /// `ui.panel.config.zwave_js.security_classes.S2_AccessControl.title`
    var securityClassesS2AccessControlTitle = "S2 Access Control"
    /// `ui.panel.config.zwave_js.security_classes.S2_AccessControl.description`
    var securityClassesS2AccessControlDescription = "Example: Door locks and garage doors"
    /// `ui.panel.config.zwave_js.security_classes.S0_Legacy.title`
    var securityClassesS0LegacyTitle = "S0 Legacy"
    /// `ui.panel.config.zwave_js.security_classes.S0_Legacy.description`
    var securityClassesS0LegacyDescription = "Example: Legacy door locks without S2 support"
    /// `ui.panel.config.zwave_js.remove_node.title`
    var removeNodeTitle = "Remove device"
    /// `ui.panel.config.zwave_js.remove_node.introduction`
    var removeNodeIntroduction =
        "There are two ways to remove a device from your Z-Wave network depending on the state of "
            + "the device. If the device is working, you can remove it by following the instructions that "
            + "came with your device to put it into exclusion mode. If the device is unavailable, you can "
            + "force-remove it from the network."
    /// `ui.panel.config.zwave_js.remove_node.exclusion_intro`
    var removeNodeExclusionIntro =
        "Useful when a device is stuck in another network and must be excluded before it can be included again."
    /// `ui.panel.config.zwave_js.remove_node.failed_node_intro`
    var removeNodeFailedNodeIntro: (String) -> String = { name in
        "\(name) is unable to connect to your Z-Wave network. Home Assistant can force-remove a device "
            + "for you. After removing it you might need to factory reset your device."
    }

    /// `ui.panel.config.zwave_js.remove_node.menu_exclude_device`
    var removeNodeMenuExcludeDevice = "Remove a working device"
    /// `ui.panel.config.zwave_js.remove_node.menu_remove_device`
    var removeNodeMenuRemoveDevice = "Force-remove an unavailable device"
    /// `ui.panel.config.zwave_js.remove_node.start_exclusion`
    var removeNodeStartExclusion = "Start exclusion"
    /// `ui.panel.config.zwave_js.remove_node.cancel_exclusion`
    var removeNodeCancelExclusion = "Cancel exclusion"
    /// `ui.panel.config.zwave_js.remove_node.ready_to_remove`
    var removeNodeReadyToRemove = "Ready to remove device."
    /// `ui.panel.config.zwave_js.remove_node.follow_device_instructions`
    var removeNodeFollowDeviceInstructions = "Follow the directions that came with your device."
    /// `ui.panel.config.zwave_js.remove_node.trigger_device_exclusion`
    var removeNodeTriggerDeviceExclusion = "To trigger exclusion on the device:"
    /// `ui.panel.config.zwave_js.remove_node.removing_device`
    var removeNodeRemovingDevice = "Removing device"
    /// `ui.panel.config.zwave_js.remove_node.exclusion_failed`
    var removeNodeExclusionFailed = "An error occurred. Please check the logs for more information."
    /// `ui.panel.config.zwave_js.remove_node.exclusion_finished`: "Device {id} has been removed from your Z-Wave
    /// network."
    var removeNodeExclusionFinished: (String) -> String = { id in
        "Device \(id) has been removed from your Z-Wave network."
    }

    /// `ui.panel.config.zwave_js.reinterview_node.title`
    var reinterviewNodeTitle = "Re-interview a Z-Wave device"
    /// `ui.panel.config.zwave_js.reinterview_node.introduction`
    var reinterviewNodeIntroduction =
        "Re-interview a device on your Z-Wave network. Use this feature if your device has missing "
            + "or incorrect functionality."
    /// `ui.panel.config.zwave_js.reinterview_node.battery_device_warning`
    var reinterviewNodeBatteryDeviceWarning =
        "You will need to wake battery-powered devices before starting the re-interview. Refer to "
            + "your device's manual for instructions on how to wake the device."
    /// `ui.panel.config.zwave_js.reinterview_node.run_in_background`
    var reinterviewNodeRunInBackground =
        "You can close this dialog and the interview will continue in the background."
    /// `ui.panel.config.zwave_js.reinterview_node.start_reinterview`
    var reinterviewNodeStartReinterview = "Start re-interview"
    /// `ui.panel.config.zwave_js.reinterview_node.in_progress`
    var reinterviewNodeInProgress = "The device is being interviewed. This may take some time."
    /// `ui.panel.config.zwave_js.reinterview_node.interview_failed`
    var reinterviewNodeInterviewFailed =
        "The device interview failed. Additional information may be available in the logs."
    /// `ui.panel.config.zwave_js.reinterview_node.interview_complete`
    var reinterviewNodeInterviewComplete = "Device interview complete."
    /// `ui.panel.config.zwave_js.rebuild_network_routes.title`
    var rebuildNetworkRoutesTitle = "Rebuild routes for your Z-Wave network"
    /// `ui.panel.config.zwave_js.rebuild_network_routes.introduction`
    var rebuildNetworkRoutesIntroduction =
        "Start rebuilding routes on your Z-Wave network. Rebuilding routes will cause all devices "
            + "to re-calculate their routes back to the controller and is recommended if you have recently "
            + "moved devices or your controller."
    /// `ui.panel.config.zwave_js.rebuild_network_routes.traffic_warning`
    var rebuildNetworkRoutesTrafficWarning =
        "The rebuilding process generates a large amount of traffic on the Z-Wave network. This may "
            + "cause devices to respond slowly (or not at all) while the rebuild is in progress."
    /// `ui.panel.config.zwave_js.rebuild_network_routes.start_rebuilding_routes`
    var rebuildNetworkRoutesStartRebuildingRoutes = "Start rebuilding routes"
    /// `ui.panel.config.zwave_js.rebuild_network_routes.in_progress`
    var rebuildNetworkRoutesInProgress = "Rebuild of network routes is in progress. This will take some time."
    /// `ui.panel.config.zwave_js.rebuild_network_routes.run_in_background`
    var rebuildNetworkRoutesRunInBackground =
        "You can close this dialog and the rebuild of network routes will continue in the background."
    /// `ui.panel.config.zwave_js.rebuild_network_routes.stop_rebuilding_routes`
    var rebuildNetworkRoutesStopRebuildingRoutes = "Stop rebuilding routes"
    /// `ui.panel.config.zwave_js.rebuild_network_routes.rebuilding_routes_complete`
    var rebuildNetworkRoutesRebuildingRoutesComplete = "Routes have been rebuilt."
    /// `ui.panel.config.zwave_js.rebuild_network_routes.rebuilding_routes_failed`
    var rebuildNetworkRoutesRebuildingRoutesFailed =
        "Route rebuilding failed. Additional information may be available in the logs."
    /// `ui.panel.config.zwave_js.rebuild_network_routes.rebuilding_routes_cancelled`
    var rebuildNetworkRoutesRebuildingRoutesCancelled = "Rebuilding network routes has been cancelled."
    /// `ui.panel.config.zwave_js.rebuild_network_routes.progress.in_progress`: "{count} in progress"
    var rebuildNetworkRoutesProgressInProgress: (Int) -> String = { count in
        "\(count) in progress"
    }

    /// `ui.panel.config.zwave_js.rebuild_network_routes.progress.completed`: "{count} completed"
    var rebuildNetworkRoutesProgressCompleted: (Int) -> String = { count in
        "\(count) completed"
    }

    /// `ui.panel.config.zwave_js.rebuild_network_routes.progress.failed`: "{count} failed"
    var rebuildNetworkRoutesProgressFailed: (Int) -> String = { count in
        "\(count) failed"
    }

    /// `ui.panel.config.zwave_js.rebuild_network_routes.progress.skipped`: "{count} skipped"
    var rebuildNetworkRoutesProgressSkipped: (Int) -> String = { count in
        "\(count) skipped"
    }

    /// `ui.panel.config.zwave_js.rebuild_network_routes.details.pending`: "{count} pending devices"
    var rebuildNetworkRoutesDetailsPending: (Int) -> String = { count in
        "\(count) pending devices"
    }

    /// `ui.panel.config.zwave_js.rebuild_network_routes.details.done`: "{count} completed devices"
    var rebuildNetworkRoutesDetailsDone: (Int) -> String = { count in
        "\(count) completed devices"
    }

    /// `ui.panel.config.zwave_js.rebuild_network_routes.details.failed`: "{count} failed devices"
    var rebuildNetworkRoutesDetailsFailed: (Int) -> String = { count in
        "\(count) failed devices"
    }

    /// `ui.panel.config.zwave_js.rebuild_network_routes.details.skipped`: "{count} skipped devices"
    var rebuildNetworkRoutesDetailsSkipped: (Int) -> String = { count in
        "\(count) skipped devices"
    }

    /// `ui.panel.config.zwave_js.rebuild_network_routes.details.no_devices`
    var rebuildNetworkRoutesDetailsNoDevices = "No devices"
    /// `ui.panel.config.zwave_js.rebuild_node_routes.title`
    var rebuildNodeRoutesTitle = "Rebuild routes for a Z-Wave device"
    /// `ui.panel.config.zwave_js.rebuild_node_routes.introduction`
    var rebuildNodeRoutesIntroduction: (String) -> String = { device in
        "Assign new routes between \(device) and the adapter. This can help with communication issues "
            + "if you have recently moved the device or your adapter."
    }

    /// `ui.panel.config.zwave_js.rebuild_node_routes.traffic_warning`
    var rebuildNodeRoutesTrafficWarning =
        "The route rebuilding process generates a large amount of traffic on the Z-Wave network. "
            + "This may cause devices to respond slowly (or not at all) while the rebuilding is in progress."
    /// `ui.panel.config.zwave_js.rebuild_node_routes.start_rebuilding_routes`
    var rebuildNodeRoutesStartRebuildingRoutes = "Rebuild routes for device"
    /// `ui.panel.config.zwave_js.rebuild_node_routes.rebuilding_routes_failed`: "{device} routes could not be rebuild."
    var rebuildNodeRoutesRebuildingRoutesFailed: (String) -> String = { device in
        "\(device) routes could not be rebuild."
    }

    /// `ui.panel.config.zwave_js.rebuild_node_routes.rebuilding_routes_failed_check_logs`
    var rebuildNodeRoutesRebuildingRoutesFailedCheckLogs =
        "Additional information may be available in the logs."
    /// `ui.panel.config.zwave_js.rebuild_node_routes.rebuilding_routes_complete`: "{device} routes have been rebuilt."
    var rebuildNodeRoutesRebuildingRoutesComplete: (String) -> String = { device in
        "\(device) routes have been rebuilt."
    }

    /// `ui.panel.config.zwave_js.rebuild_node_routes.in_progress`: "{device} routes rebuild is in progress."
    var rebuildNodeRoutesInProgress: (String) -> String = { device in
        "\(device) routes rebuild is in progress."
    }

    /// `ui.panel.config.zwave_js.rebuild_node_routes.routes_rebuild_in_progress`
    var rebuildNodeRoutesRoutesRebuildInProgress =
        "A Z-Wave routes rebuild is already in progress. Please wait for it to finish before rebuilding "
            + "routes for an individual device."
    /// `ui.panel.config.zwave_js.refresh_node_values.title`
    var refreshNodeValuesTitle = "Refresh device values"
    /// `ui.panel.config.zwave_js.refresh_node_values.introduction`
    var refreshNodeValuesIntroduction: (String) -> String = { device in
        "Ask \(device) to report its current values. Use this if values in Home Assistant are out "
            + "of date. This is quicker than a re-interview, which also rediscovers what the device supports."
    }

    /// `ui.panel.config.zwave_js.refresh_node_values.values_to_refresh`
    var refreshNodeValuesValuesToRefresh = "Values to refresh"
    /// `ui.panel.config.zwave_js.refresh_node_values.all_values`
    var refreshNodeValuesAllValues = "All values"
    /// `ui.panel.config.zwave_js.refresh_node_values.battery_device_warning`
    var refreshNodeValuesBatteryDeviceWarning =
        "Battery-powered devices only respond when they are awake. Refer to your device's manual "
            + "for instructions on how to wake the device."
    /// `ui.panel.config.zwave_js.refresh_node_values.start_refresh`
    var refreshNodeValuesStartRefresh = "Refresh values"
    /// `ui.panel.config.zwave_js.refresh_node_values.capabilities_failed`
    var refreshNodeValuesCapabilitiesFailed: (String) -> String = { error in
        "The command classes of this device could not be loaded, so you can only refresh all values: "
            + "\(error)"
    }

    /// `ui.panel.config.zwave_js.refresh_node_values.sending`: "Asking {device} to refresh its values."
    var refreshNodeValuesSending: (String) -> String = { device in
        "Asking \(device) to refresh its values."
    }

    /// `ui.panel.config.zwave_js.refresh_node_values.refresh_failed`: "The values of {device} could not be refreshed."
    var refreshNodeValuesRefreshFailed: (String) -> String = { device in
        "The values of \(device) could not be refreshed."
    }

    /// `ui.panel.config.zwave_js.refresh_node_values.refresh_requested`
    var refreshNodeValuesRefreshRequested: (String) -> String = { device in
        "\(device) has been asked to report its current values. They will update in Home Assistant "
            + "as the device reports them."
    }

    /// `ui.panel.config.zwave_js.update_firmware.title`
    var updateFirmwareTitle = "Update device firmware"
    /// `ui.panel.config.zwave_js.update_firmware.warning`
    var updateFirmwareWarning =
        "WARNING: Firmware updates can brick your device if you do not correctly follow the manufacturer's "
            + "guidance. The Home Assistant and Z-Wave JS teams do not take any responsibility for any "
            + "damages to your device as a result of the firmware update and will not be able to help you "
            + "if you brick your device. Would you still like to continue?"
    /// `ui.panel.config.zwave_js.update_firmware.warning_controller`
    var updateFirmwareWarningController =
        "WARNING: Firmware updates can brick your adapter if you do not use the right firmware files, "
            + "or if you attempt to stop the firmware update before it completes. The Home Assistant and "
            + "Z-Wave JS teams do not take any responsibility for any damages to your adapter as a result "
            + "of the firmware update and will not be able to help you if you brick your adapter. Would "
            + "you still like to continue?"
    /// `ui.panel.config.zwave_js.update_firmware.introduction`: "Select the firmware file you would like to use to
    /// update {device}."
    var updateFirmwareIntroduction: (String) -> String = { device in
        "Select the firmware file you would like to use to update \(device)."
    }

    /// `ui.panel.config.zwave_js.update_firmware.introduction_controller`
    var updateFirmwareIntroductionController: (String) -> String = { device in
        "Select the firmware file you would like to use to update \(device). Note that once you start "
            + "a firmware update, you MUST wait for the update to complete."
    }

    /// `ui.panel.config.zwave_js.update_firmware.firmware_target_intro`
    var updateFirmwareFirmwareTargetIntro =
        "Select the firmware target (0 for the Z-Wave chip, ≥1 for other chips if they exist) for this update."
    /// `ui.panel.config.zwave_js.update_firmware.firmware_target`
    var updateFirmwareFirmwareTarget = "Firmware target (chip)"
    /// `ui.panel.config.zwave_js.update_firmware.uploading`: "Uploading {name}. Please do not close this dialog."
    var updateFirmwareUploading: (String) -> String = { name in
        "Uploading \(name). Please do not close this dialog."
    }

    /// `ui.panel.config.zwave_js.update_firmware.device_asleep`
    var updateFirmwareDeviceAsleep = "The device is asleep. Wake the device to start the update."
    /// `ui.panel.config.zwave_js.update_firmware.upload_firmware`
    var updateFirmwareUploadFirmware = "Upload firmware"
    /// `ui.panel.config.zwave_js.update_firmware.upload_failed`
    var updateFirmwareUploadFailed = "Upload failed"
    /// `ui.panel.config.zwave_js.update_firmware.begin_update`
    var updateFirmwareBeginUpdate = "Begin firmware update"
    /// `ui.panel.config.zwave_js.update_firmware.queued`
    var updateFirmwareQueued: (String) -> String = { device in
        "The firmware update is ready to be sent to \(device) but the device is asleep, wake the "
            + "device to start the update."
    }

    /// `ui.panel.config.zwave_js.update_firmware.close_queued`
    var updateFirmwareCloseQueued =
        "If you close this dialog, the update will continue to be queued in the background and start "
            + "automatically once the device wakes up."
    /// `ui.panel.config.zwave_js.update_firmware.awake`: "The firmware update should start being sent to {device}
    /// shortly."
    var updateFirmwareAwake: (String) -> String = { device in
        "The firmware update should start being sent to \(device) shortly."
    }

    /// `ui.panel.config.zwave_js.update_firmware.close`
    var updateFirmwareClose = "If you close this dialog, the update will continue in the background."
    /// `ui.panel.config.zwave_js.update_firmware.in_progress`: "The firmware update on {device} is in progress
    /// ({progress}%)."
    var updateFirmwareInProgress: (String, String) -> String = { device, progress in
        "The firmware update on \(device) is in progress (\(progress)%)."
    }

    /// `ui.panel.config.zwave_js.update_firmware.abort`
    var updateFirmwareAbort = "Abort firmware update"
    /// `ui.panel.config.zwave_js.update_firmware.abort_failed`
    var updateFirmwareAbortFailed = "Abort failed"
    /// `ui.panel.config.zwave_js.update_firmware.confirm_abort`: "Are you sure you want to abort the firmware update on
    /// {device}?"
    var updateFirmwareConfirmAbort: (String) -> String = { device in
        "Are you sure you want to abort the firmware update on \(device)?"
    }

    /// `ui.panel.config.zwave_js.update_firmware.finished_status.success`: "Successfully updated firmware on {device}:
    /// {message}."
    var updateFirmwareFinishedStatusSuccess: (String, String) -> String = { device, message in
        "Successfully updated firmware on \(device): \(message)."
    }

    /// `ui.panel.config.zwave_js.update_firmware.finished_status.error`: "Unable to update firmware on {device}:
    /// {message}."
    var updateFirmwareFinishedStatusError: (String, String) -> String = { device, message in
        "Unable to update firmware on \(device): \(message)."
    }

    /// `ui.panel.config.zwave_js.update_firmware.finished_status.try_again`
    var updateFirmwareFinishedStatusTryAgain =
        "To attempt the firmware update again, select the new firmware file you would like to use."
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.done`
    var updateFirmwareFinishedStatusDone =
        "The firmware update is complete! If you want to attempt another firmware update on this "
            + "device, please wait until it gets re-interviewed."
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.done_controller`
    var updateFirmwareFinishedStatusDoneController =
        "The firmware update is complete! Your adapter is being restarted and your network will temporarily "
            + "be unavailable."
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_Timeout`
    var updateFirmwareFinishedStatusErrorTimeout = "Timed out"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_Checksum`
    var updateFirmwareFinishedStatusErrorChecksum = "Checksum error"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_TransmissionFailed`
    var updateFirmwareFinishedStatusErrorTransmissionFailed = "Transmission failed"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_InvalidManufacturerID`
    var updateFirmwareFinishedStatusErrorInvalidManufacturerID = "Invalid manufacturer ID"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_InvalidFirmwareID`
    var updateFirmwareFinishedStatusErrorInvalidFirmwareID = "Invalid firmware ID"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_InvalidFirmwareTarget`
    var updateFirmwareFinishedStatusErrorInvalidFirmwareTarget = "Invalid firmware target"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_InvalidHeaderInformation`
    var updateFirmwareFinishedStatusErrorInvalidHeaderInformation = "Invalid header information"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_InvalidHeaderFormat`
    var updateFirmwareFinishedStatusErrorInvalidHeaderFormat = "Invalid header format"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_InsufficientMemory`
    var updateFirmwareFinishedStatusErrorInsufficientMemory = "Insufficient memory"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_InvalidHardwareVersion`
    var updateFirmwareFinishedStatusErrorInvalidHardwareVersion = "Invalid hardware version"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.OK_WaitingForActivation`
    var updateFirmwareFinishedStatusOkWaitingForActivation = "Waiting for activation"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.OK_NoRestart`
    var updateFirmwareFinishedStatusOkNoRestart = "No restart"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.OK_RestartPending`
    var updateFirmwareFinishedStatusOkRestartPending = "Restart pending"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_RetryLimitReached`
    var updateFirmwareFinishedStatusErrorRetryLimitReached = "Retry limit reached"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_Aborted`
    var updateFirmwareFinishedStatusErrorAborted = "Update aborted by bootloader"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.Error_NotSupported`
    var updateFirmwareFinishedStatusErrorNotSupported = "Firmware updates not supported"
    /// `ui.panel.config.zwave_js.update_firmware.finished_status.OK`
    var updateFirmwareFinishedStatusOk = "Success"
    /// `ui.panel.config.zwave_js.logs.caption`
    var logsCaption = "Logs"
    /// `ui.panel.config.zwave_js.logs.title`
    var logsTitle = "Z-Wave logs"
    /// `ui.panel.config.zwave_js.logs.log_level`
    var logsLogLevel = "Log level"
    /// `ui.panel.config.zwave_js.logs.subscribed_to_logs`
    var logsSubscribedToLogs = "Subscribed to Z-Wave log messages…"
    /// `ui.panel.config.zwave_js.logs.log_level_changed`: "Log level changed to: {level}"
    var logsLogLevelChanged: (String) -> String = { level in
        "Log level changed to: \(level)"
    }

    /// `ui.panel.config.zwave_js.logs.download_logs`
    var logsDownloadLogs = "Download logs"
    /// `ui.panel.config.zwave_js.visualization.controller`
    var visualizationController = "Controller"
    /// `ui.panel.config.zwave_js.visualization.node`
    var visualizationNode = "Node"
    /// `ui.panel.config.zwave_js.visualization.asleep_node`
    var visualizationAsleepNode = "Asleep node"
    /// `ui.panel.config.zwave_js.visualization.dead_node`
    var visualizationDeadNode = "Dead node"
    /// `ui.panel.config.zwave_js.visualization.toggle_live`
    var visualizationToggleLive = "Toggle live updates"
    /// `ui.panel.config.zwave_js.visualization.node_id`
    var visualizationNodeId = "Node ID"
    /// `ui.panel.config.zwave_js.visualization.manufacturer`
    var visualizationManufacturer = "Manufacturer"
    /// `ui.panel.config.zwave_js.visualization.model`
    var visualizationModel = "Model"
    /// `ui.panel.config.zwave_js.visualization.status`
    var visualizationStatus = "Status"
    /// `ui.panel.config.zwave_js.visualization.version`
    var visualizationVersion = "Version"
    /// `ui.panel.config.zwave_js.visualization.data_rate`
    var visualizationDataRate = "Data rate"
    /// `ui.panel.config.zwave_js.visualization.area`
    var visualizationArea = "Area"
    /// `ui.panel.config.zwave_js.visualization.neighbor`
    var visualizationNeighbor = "In range of each other"
    /// `ui.panel.config.zwave_js.visualization.toggle_neighbors`
    var visualizationToggleNeighbors =
        "Toggle neighbor connections. Loading neighbor data temporarily turns off the Z-Wave adapter."
    /// `ui.panel.config.zwave_js.visualization.neighbors_error`
    var visualizationNeighborsError = "Failed to load neighbor connections"
    /// `ui.panel.config.zwave_js.node_status.0`
    var nodeStatus0 = "Unknown"
    /// `ui.panel.config.zwave_js.node_status.1`
    var nodeStatus1 = "Asleep"
    /// `ui.panel.config.zwave_js.node_status.2`
    var nodeStatus2 = "Awake"
    /// `ui.panel.config.zwave_js.node_status.3`
    var nodeStatus3 = "Dead"
    /// `ui.panel.config.zwave_js.node_status.4`
    var nodeStatus4 = "Alive"
    /// `ui.panel.config.zwave_js.protocol_data_rate.0`
    var protocolDataRate0 = "Unspecified"
    /// `ui.panel.config.zwave_js.protocol_data_rate.1`
    var protocolDataRate1 = "Z-Wave 9.6 kbps"
    /// `ui.panel.config.zwave_js.protocol_data_rate.2`
    var protocolDataRate2 = "Z-Wave 40 kbps"
    /// `ui.panel.config.zwave_js.protocol_data_rate.3`
    var protocolDataRate3 = "Z-Wave 100 kbps"
    /// `ui.panel.config.zwave_js.protocol_data_rate.4`
    var protocolDataRate4 = "Long Range 100 kbps"
    /// `ui.panel.config.zwave_js.picker.title`
    var pickerTitle = "Select Z-Wave network"
    /// `ui.panel.config.zwave_js.picker.no_entries`
    var pickerNoEntries = "No Z-Wave networks configured. Set up the Z-Wave integration first."
    /// `ui.panel.config.zwave_js.credentials.manage`
    var credentialsManage = "Manage access"
    /// `ui.panel.config.zwave_js.credentials.dialog_title`
    var credentialsDialogTitle = "Manage access"
    /// `ui.panel.config.zwave_js.credentials.users.title`
    var credentialsUsersTitle = "Users"
    /// `ui.panel.config.zwave_js.credentials.users.add`
    var credentialsUsersAdd = "Add user"
    /// `ui.panel.config.zwave_js.credentials.users.edit`
    var credentialsUsersEdit = "Edit user"
    /// `ui.panel.config.zwave_js.credentials.users.delete`
    var credentialsUsersDelete = "Delete user"
    /// `ui.panel.config.zwave_js.credentials.users.delete_all`
    var credentialsUsersDeleteAll = "Delete all users"
    /// `ui.panel.config.zwave_js.credentials.users.name`
    var credentialsUsersName = "Name"
    /// `ui.panel.config.zwave_js.credentials.users.type`
    var credentialsUsersType = "Type"
    /// `ui.panel.config.zwave_js.credentials.users.no_users`
    var credentialsUsersNoUsers = "No users configured"
    /// `ui.panel.config.zwave_js.credentials.users.unnamed_user`: "User {index}"
    var credentialsUsersUnnamedUser: (String) -> String = { index in
        "User \(index)"
    }

    /// `ui.panel.config.zwave_js.credentials.users.credential_count`: "{count, plural,\n  one {# credential}\n  other
    /// {# credentials}\n}"
    var credentialsUsersCredentialCount: (Int) -> String = { count in
        "\(count == 1 ? "\(count) credential" : "\(count) credentials")"
    }

    /// `ui.panel.config.zwave_js.credentials.users.user_types.general.label`
    var credentialsUsersUserTypesGeneralLabel = "General"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.general.description`
    var credentialsUsersUserTypesGeneralDescription = "Can operate the lock"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.programming.label`
    var credentialsUsersUserTypesProgrammingLabel = "Programming"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.programming.description`
    var credentialsUsersUserTypesProgrammingDescription =
        "Can program the device, manage users, and can operate the lock"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.non_access.label`
    var credentialsUsersUserTypesNonAccessLabel = "Non-access"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.non_access.description`
    var credentialsUsersUserTypesNonAccessDescription =
        "Is recognized, but cannot open the lock (only sends events)"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.duress.label`
    var credentialsUsersUserTypesDuressLabel = "Duress"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.duress.description`
    var credentialsUsersUserTypesDuressDescription = "Can open the lock, but sends an alarm to the hub"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.disposable.label`
    var credentialsUsersUserTypesDisposableLabel = "Disposable"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.disposable.description`
    var credentialsUsersUserTypesDisposableDescription = "Can open the lock once, disabled after first use"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.expiring.label`
    var credentialsUsersUserTypesExpiringLabel = "Expiring"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.expiring.description`
    var credentialsUsersUserTypesExpiringDescription =
        "Can operate the lock. Access gets disabled after a certain time when first used."
    /// `ui.panel.config.zwave_js.credentials.users.user_types.remote_only.label`
    var credentialsUsersUserTypesRemoteOnlyLabel = "Remote only"
    /// `ui.panel.config.zwave_js.credentials.users.user_types.remote_only.description`
    var credentialsUsersUserTypesRemoteOnlyDescription = "Can only operate the lock remotely"
    /// `ui.panel.config.zwave_js.credentials.credential_types.pin_code`
    var credentialsCredentialTypesPinCode = "PIN code"
    /// `ui.panel.config.zwave_js.credentials.credential_types.password`
    var credentialsCredentialTypesPassword = "Password"
    /// `ui.panel.config.zwave_js.credentials.credential_data.type`
    var credentialsCredentialDataType = "Credential type"
    /// `ui.panel.config.zwave_js.credentials.credential_data.pin_code`
    var credentialsCredentialDataPinCode = "PIN code"
    /// `ui.panel.config.zwave_js.credentials.credential_data.password`
    var credentialsCredentialDataPassword = "Password"
    /// `ui.panel.config.zwave_js.credentials.credential_data.placeholder`: "{min}-{max} characters"
    var credentialsCredentialDataPlaceholder: (String, String) -> String = { min, max in
        "\(min)-\(max) characters"
    }

    /// `ui.panel.config.zwave_js.credentials.credential_data.placeholder_pin`: "{min}-{max} digits"
    var credentialsCredentialDataPlaceholderPin: (String, String) -> String = { min, max in
        "\(min)-\(max) digits"
    }

    /// `ui.panel.config.zwave_js.credentials.errors.load_failed`
    var credentialsErrorsLoadFailed = "Failed to load credential information"
    /// `ui.panel.config.zwave_js.credentials.errors.save_failed`
    var credentialsErrorsSaveFailed = "Failed to save changes"
    /// `ui.panel.config.zwave_js.credentials.errors.empty_response`
    var credentialsErrorsEmptyResponse = "The device did not return a response. Please try again."
    /// `ui.panel.config.zwave_js.credentials.errors.no_user_management`
    var credentialsErrorsNoUserManagement =
        "This device does not support user management. Users and credentials cannot be managed here."
    /// `ui.panel.config.zwave_js.credentials.errors.no_compatible_credential_types`
    var credentialsErrorsNoCompatibleCredentialTypes =
        "This device does not support any credential types that can be managed here."
    /// `ui.panel.config.zwave_js.credentials.errors.no_compatible_user_types`
    var credentialsErrorsNoCompatibleUserTypes =
        "This device has no user types that can be managed here. New users cannot be added."
    /// `ui.panel.config.zwave_js.credentials.errors.name_required`
    var credentialsErrorsNameRequired = "Please enter a name for this user."
    /// `ui.panel.config.zwave_js.credentials.errors.credential_required`
    var credentialsErrorsCredentialRequired = "Please enter a credential value."
    /// `ui.panel.config.zwave_js.credentials.errors.credential_length`: "Credential must be {min}-{max} characters."
    var credentialsErrorsCredentialLength: (String, String) -> String = { min, max in
        "Credential must be \(min)-\(max) characters."
    }

    /// `ui.panel.config.zwave_js.credentials.errors.pin_digits_only`
    var credentialsErrorsPinDigitsOnly = "PIN code must contain only numbers."
    /// `ui.panel.config.zwave_js.credentials.errors.add_user_failed`: "Could not add user. {message}."
    var credentialsErrorsAddUserFailed: (String) -> String = { message in
        "Could not add user. \(message)."
    }

    /// `ui.panel.config.zwave_js.credentials.confirm_delete_user`
    var credentialsConfirmDeleteUser: (String) -> String = { name in
        "Are you sure you want to delete user \(name)? All credentials for this user will also be "
            + "deleted."
    }

    /// `ui.panel.config.zwave_js.credentials.confirm_delete_all_users`
    var credentialsConfirmDeleteAllUsers =
        "Are you sure you want to delete all users? All credentials will also be deleted. This cannot be undone."

    // MARK: `ui.panel.config.integrations.config_entry.state`

    /// `ui.panel.config.integrations.config_entry.state.loaded`
    var entryStateLoaded = "Loaded"
    /// `ui.panel.config.integrations.config_entry.state.setup_error`
    var entryStateSetupError = "Failed to set up"
    /// `ui.panel.config.integrations.config_entry.state.migration_error`
    var entryStateMigrationError = "Migration error"
    /// `ui.panel.config.integrations.config_entry.state.setup_retry`
    var entryStateSetupRetry = "Failed setup, will retry"
    /// `ui.panel.config.integrations.config_entry.state.not_loaded`
    var entryStateNotLoaded = "Not loaded"
    /// `ui.panel.config.integrations.config_entry.state.failed_unload`
    var entryStateFailedUnload = "Failed to unload"
    /// `ui.panel.config.integrations.config_entry.state.setup_in_progress`
    var entryStateSetupInProgress = "Initializing"
    /// `ui.panel.config.integrations.config_entry.state.unload_in_progress`
    var entryStateUnloadInProgress = "Unloading"
    init() {}
}
