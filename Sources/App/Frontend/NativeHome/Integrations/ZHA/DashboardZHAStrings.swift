import Foundation
import HADashboardPanelsKit

/// The words of the Zigbee panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
struct DashboardZHAStrings {
    // MARK: `ui.panel.config.zha`

    /// `ui.panel.config.zha.common.clusters`
    var commonClusters = "Clusters"
    /// `ui.panel.config.zha.common.manufacturer_code_override`
    var commonManufacturerCodeOverride = "Manufacturer code override"
    /// `ui.panel.config.zha.common.value`
    var commonValue = "Value"
    /// `ui.panel.config.zha.configuration_page.status_title`
    var configurationPageStatusTitle = "status"
    /// `ui.panel.config.zha.configuration_page.status_online`
    var configurationPageStatusOnline = "Online"
    /// `ui.panel.config.zha.configuration_page.status_offline`
    var configurationPageStatusOffline = "Offline"
    /// `ui.panel.config.zha.configuration_page.devices`: "{count} {count, plural,\n one {device}\n other {devices}\n}"
    var configurationPageDevices: (Int) -> String = { count in
        "\(count) \(count == 1 ? "device" : "devices")"
    }

    /// `ui.panel.config.zha.configuration_page.devices_offline`: "{count} offline"
    var configurationPageDevicesOffline: (Int) -> String = { count in
        "\(count) offline"
    }

    /// `ui.panel.config.zha.configuration_page.device_count`: "{count} {count, plural,\n one {device}\n other
    /// {devices}\n}"
    var configurationPageDeviceCount: (Int) -> String = { count in
        "\(count) \(count == 1 ? "device" : "devices")"
    }

    /// `ui.panel.config.zha.configuration_page.entity_count`: "{count} {count, plural,\n one {entity}\n other
    /// {entities}\n}"
    var configurationPageEntityCount: (Int) -> String = { count in
        "\(count) \(count == 1 ? "entity" : "entities")"
    }

    /// `ui.panel.config.zha.configuration_page.group_count`: "{count} {count, plural,\n one {group}\n other
    /// {groups}\n}"
    var configurationPageGroupCount: (Int) -> String = { count in
        "\(count) \(count == 1 ? "group" : "groups")"
    }

    /// `ui.panel.config.zha.configuration_page.show_map`
    var configurationPageShowMap = "Show map"
    /// `ui.panel.config.zha.configuration_page.update_button`
    var configurationPageUpdateButton = "Update configuration"
    /// `ui.panel.config.zha.configuration_page.download_backup`
    var configurationPageDownloadBackup = "Download backup"
    /// `ui.panel.config.zha.configuration_page.download_backup_description`
    var configurationPageDownloadBackupDescription = "Save your Zigbee network configuration to a file"
    /// `ui.panel.config.zha.configuration_page.download_backup_action`
    var configurationPageDownloadBackupAction = "Download"
    /// `ui.panel.config.zha.configuration_page.backup_failed`
    var configurationPageBackupFailed = "Failed to create backup"
    /// `ui.panel.config.zha.configuration_page.backup_incomplete_title`
    var configurationPageBackupIncompleteTitle = "Backup is incomplete"
    /// `ui.panel.config.zha.configuration_page.backup_incomplete_text`
    var configurationPageBackupIncompleteText =
        "A backup has been created but it is incomplete and cannot be restored. This is a limitation "
            + "of your adapter's firmware."
    /// `ui.panel.config.zha.configuration_page.migrate_radio`
    var configurationPageMigrateRadio = "Migrate adapter"
    /// `ui.panel.config.zha.configuration_page.migrate_radio_description`
    var configurationPageMigrateRadioDescription = "Move your Zigbee network to a different adapter"
    /// `ui.panel.config.zha.configuration_page.migrate_radio_action`
    var configurationPageMigrateRadioAction = "Migrate"
    /// `ui.panel.config.zha.configuration_page.group_members_assume_state_label`
    var configurationPageGroupMembersAssumeStateLabel = "Assume state of group"
    /// `ui.panel.config.zha.configuration_page.enable_identify_on_join_label`
    var configurationPageEnableIdentifyOnJoinLabel = "Identify on join"
    /// `ui.panel.config.zha.configuration_page.default_light_transition_label`
    var configurationPageDefaultLightTransitionLabel = "Light transition time"
    /// `ui.panel.config.zha.configuration_page.enhanced_light_transition_label`
    var configurationPageEnhancedLightTransitionLabel = "Smooth transition power-on"
    /// `ui.panel.config.zha.configuration_page.light_transitioning_flag_label`
    var configurationPageLightTransitioningFlagLabel = "Prevent slider jumping during transitions"
    /// `ui.panel.config.zha.configuration_page.consider_unavailable_mains_label`
    var configurationPageConsiderUnavailableMainsLabel = "Consider mains-powered devices unavailable after"
    /// `ui.panel.config.zha.configuration_page.consider_unavailable_battery_label`
    var configurationPageConsiderUnavailableBatteryLabel = "Consider battery-powered devices unavailable after"
    /// `ui.panel.config.zha.configuration_page.enable_mains_startup_polling_label`
    var configurationPageEnableMainsStartupPollingLabel = "Refresh mains-powered devices state on startup"
    /// `ui.panel.config.zha.configuration_page.my_network_title`
    var configurationPageMyNetworkTitle = "My network"
    /// `ui.panel.config.zha.configuration_page.options_title`
    var configurationPageOptionsTitle = "Options"
    /// `ui.panel.config.zha.configuration_page.options_description`
    var configurationPageOptionsDescription = "Configure device behavior and network timeouts"
    /// `ui.panel.config.zha.configuration_page.network_info_title`
    var configurationPageNetworkInfoTitle = "Network information"
    /// `ui.panel.config.zha.configuration_page.network_info_description`
    var configurationPageNetworkInfoDescription = "View channel and coordinator details"
    /// `ui.panel.config.zha.configuration_page.network_health_title`
    var configurationPageNetworkHealthTitle = "Network health"
    /// `ui.panel.config.zha.configuration_page.network_health_description`
    var configurationPageNetworkHealthDescription = "Check signal strength and reachability of your devices"
    /// `ui.panel.config.zha.configuration_page.network_health_attention`
    var configurationPageNetworkHealthAttention: (Int) -> String = { count in
        "\(count == 1 ? "\(count) device needs" : "\(count) devices need") attention"
    }

    /// `ui.panel.config.zha.configuration_page.backup_restore_title`
    var configurationPageBackupRestoreTitle = "Backup and restore"
    /// `ui.panel.config.zha.configuration_page.backup_restore_description_short`
    var configurationPageBackupRestoreDescriptionShort = "Download or migrate your Zigbee network backup"
    /// `ui.panel.config.zha.configuration_page.backup_restore_description`
    var configurationPageBackupRestoreDescription =
        "Back up or restore your Zigbee adapter. The backup only contains your network information."
    /// `ui.panel.config.zha.configuration_page.group_members_assume_state_description`
    var configurationPageGroupMembersAssumeStateDescription =
        "The group entity state is optimistically based on the states of its members"
    /// `ui.panel.config.zha.configuration_page.enable_identify_on_join_description`
    var configurationPageEnableIdentifyOnJoinDescription =
        "Show an identify effect on devices when they join the network"
    /// `ui.panel.config.zha.configuration_page.channel_description`
    var configurationPageChannelDescription = "The Zigbee channel used by the network"
    /// `ui.panel.config.zha.configuration_page.default_light_transition_description`
    var configurationPageDefaultLightTransitionDescription =
        "Default transition time for light changes in seconds"
    /// `ui.panel.config.zha.configuration_page.enhanced_light_transition_description`
    var configurationPageEnhancedLightTransitionDescription =
        "Lights fade in directly to the chosen color or warmth, without briefly flashing the old setting"
    /// `ui.panel.config.zha.configuration_page.light_transitioning_flag_description`
    var configurationPageLightTransitioningFlagDescription =
        "Keeps the brightness slider at the chosen level during light fades so it does not jump around"
    /// `ui.panel.config.zha.configuration_page.consider_unavailable_mains_description`
    var configurationPageConsiderUnavailableMainsDescription =
        "How long to wait before showing a mains-powered device as unavailable when it stops responding"
    /// `ui.panel.config.zha.configuration_page.consider_unavailable_battery_description`
    var configurationPageConsiderUnavailableBatteryDescription =
        "How long to wait before showing a battery-powered device as unavailable when it stops responding"
    /// `ui.panel.config.zha.configuration_page.enable_mains_startup_polling_description`
    var configurationPageEnableMainsStartupPollingDescription =
        "Get the current state of mains-powered devices when Home Assistant starts"
    /// `ui.panel.config.zha.configuration_page.channel_label`
    var configurationPageChannelLabel = "Channel"
    /// `ui.panel.config.zha.configuration_page.radio_type`
    var configurationPageRadioType = "Radio type"
    /// `ui.panel.config.zha.configuration_page.serial_port`
    var configurationPageSerialPort = "Serial port"
    /// `ui.panel.config.zha.configuration_page.baudrate`
    var configurationPageBaudrate = "Baudrate"
    /// `ui.panel.config.zha.configuration_page.custom_seconds`
    var configurationPageCustomSeconds = "Custom"
    /// `ui.panel.config.zha.configuration_page.timeout_30_min`: "30 minutes{default}"
    var configurationPageTimeout30Min: (String) -> String = { defaultLabel in
        "30 minutes\(defaultLabel)"
    }

    /// `ui.panel.config.zha.configuration_page.timeout_1_hour`: "1 hour{default}"
    var configurationPageTimeout1Hour: (String) -> String = { defaultLabel in
        "1 hour\(defaultLabel)"
    }

    /// `ui.panel.config.zha.configuration_page.timeout_2_hours`: "2 hours{default}"
    var configurationPageTimeout2Hours: (String) -> String = { defaultLabel in
        "2 hours\(defaultLabel)"
    }

    /// `ui.panel.config.zha.configuration_page.timeout_6_hours`: "6 hours{default}"
    var configurationPageTimeout6Hours: (String) -> String = { defaultLabel in
        "6 hours\(defaultLabel)"
    }

    /// `ui.panel.config.zha.configuration_page.timeout_12_hours`: "12 hours{default}"
    var configurationPageTimeout12Hours: (String) -> String = { defaultLabel in
        "12 hours\(defaultLabel)"
    }

    /// `ui.panel.config.zha.configuration_page.timeout_24_hours`: "24 hours{default}"
    var configurationPageTimeout24Hours: (String) -> String = { defaultLabel in
        "24 hours\(defaultLabel)"
    }

    /// `ui.panel.config.zha.configuration_page.timeout_default`
    var configurationPageTimeoutDefault = "default"
    /// `ui.panel.config.zha.configuration_page.timeout_custom`
    var configurationPageTimeoutCustom = "Custom"
    /// `ui.panel.config.zha.configuration_page.change_channel`
    var configurationPageChangeChannel = "Change channel"
    /// `ui.panel.config.zha.configuration_page.channel_dialog.title`
    var configurationPageChannelDialogTitle = "Multiprotocol app in use"
    /// `ui.panel.config.zha.configuration_page.channel_dialog.text`
    var configurationPageChannelDialogText =
        "Zigbee and Thread share the same adapter and must use the same channel. Change the channel "
            + "of both networks by reconfiguring multiprotocol from the hardware menu."
    /// `ui.panel.config.zha.network_health.title`
    var networkHealthTitle = "Network health"
    /// `ui.panel.config.zha.network_health.loading_error`
    var networkHealthLoadingError = "Failed to load the device list"
    /// `ui.panel.config.zha.network_health.network_title`
    var networkHealthNetworkTitle = "Your Zigbee network"
    /// `ui.panel.config.zha.network_health.snapshot`
    var networkHealthSnapshot =
        "Snapshot of your Zigbee network. Signal strength changes often, so a single weak value is not a problem."
    /// `ui.panel.config.zha.network_health.signal_strong`: "{count} strong"
    var networkHealthSignalStrong: (Int) -> String = { count in
        "\(count) strong"
    }

    /// `ui.panel.config.zha.network_health.signal_fair`: "{count} fair"
    var networkHealthSignalFair: (Int) -> String = { count in
        "\(count) fair"
    }

    /// `ui.panel.config.zha.network_health.signal_weak`: "{count} weak"
    var networkHealthSignalWeak: (Int) -> String = { count in
        "\(count) weak"
    }

    /// `ui.panel.config.zha.network_health.signal_offline`: "{count} offline"
    var networkHealthSignalOffline: (Int) -> String = { count in
        "\(count) offline"
    }

    /// `ui.panel.config.zha.network_health.updated`: "Updated {relative_time}"
    var networkHealthUpdated: (String) -> String = { relativeTime in
        "Updated \(relativeTime)"
    }

    /// `ui.panel.config.zha.network_health.lqi_value`: "LQI {lqi}"
    var networkHealthLqiValue: (String) -> String = { lqi in
        "LQI \(lqi)"
    }

    /// `ui.panel.config.zha.network_health.attention_title`
    var networkHealthAttentionTitle: (Int) -> String = { count in
        "\(count == 1 ? "\(count) device needs attention" : "\(count) devices need attention")"
    }

    /// `ui.panel.config.zha.network_health.worth_a_look`
    var networkHealthWorthALook = "Worth a look"
    /// `ui.panel.config.zha.network_health.no_devices`
    var networkHealthNoDevices = "No devices"
    /// `ui.panel.config.zha.network_health.via_router`: "via {router}"
    var networkHealthViaRouter: (String) -> String = { router in
        "via \(router)"
    }

    /// `ui.panel.config.zha.network_health.last_seen`: "last seen {time}"
    var networkHealthLastSeen: (String) -> String = { time in
        "last seen \(time)"
    }

    /// `ui.panel.config.zha.network_health.joined`: "joined {time}"
    var networkHealthJoined: (String) -> String = { time in
        "joined \(time)"
    }

    /// `ui.panel.config.zha.network_health.power_mains`
    var networkHealthPowerMains = "mains"
    /// `ui.panel.config.zha.network_health.power_battery`
    var networkHealthPowerBattery = "battery"
    /// `ui.panel.config.zha.network_health.offline`
    var networkHealthOffline = "Offline"
    /// `ui.panel.config.zha.network_health.setup_unfinished`
    var networkHealthSetupUnfinished = "Setup not finished"
    /// `ui.panel.config.zha.network_health.weak_signal`
    var networkHealthWeakSignal = "Weak signal"
    /// `ui.panel.config.zha.network_health.weak_signal_count`
    var networkHealthWeakSignalCount: (Int) -> String = { count in
        "\(count == 1 ? "\(count) device with a weak signal" : "\(count) devices with a weak signal")"
    }

    /// `ui.panel.config.zha.network_health.weak_signal_advice`
    var networkHealthWeakSignalAdvice = "Usually harmless. A mains-powered device in between helps."
    /// `ui.panel.config.zha.network_health.weak_signal_tip`
    var networkHealthWeakSignalTip =
        "Usually harmless. A mains-powered device between a weak device and its router steadies the link."
    /// `ui.panel.config.zha.network_health.low_battery`
    var networkHealthLowBattery = "Low battery"
    /// `ui.panel.config.zha.network_health.low_battery_count`
    var networkHealthLowBatteryCount: (Int) -> String = { count in
        "\(count == 1 ? "\(count) device with a low battery" : "\(count) devices with a low battery")"
    }

    /// `ui.panel.config.zha.network_health.low_battery_advice`
    var networkHealthLowBatteryAdvice = "Replace the battery before the device goes offline."
    /// `ui.panel.config.zha.network_health.low_battery_tip`
    var networkHealthLowBatteryTip = "Battery levels can drop suddenly. A weak signal drains them faster."
    /// `ui.panel.config.zha.network_health.show_map`
    var networkHealthShowMap = "Show map"
    /// `ui.panel.config.zha.add_device_page.spinner`
    var addDevicePageSpinner = "Waiting for Zigbee devices to join…"
    /// `ui.panel.config.zha.add_device_page.pairing_mode`
    var addDevicePagePairingMode: (String) -> String = { documentationLink in
        "Make sure your devices are in pairing mode. Check the instructions of your device or \(documentationLink) "
            + "on how to do this."
    }

    /// `ui.panel.config.zha.add_device_page.pairing_mode_link`
    var addDevicePagePairingModeLink = "the documentation"
    /// `ui.panel.config.zha.add_device_page.discovered_text`
    var addDevicePageDiscoveredText = "Devices will show up here once they join."
    /// `ui.panel.config.zha.add_device_page.no_devices_found`
    var addDevicePageNoDevicesFound =
        "No devices joined. Make sure they are in pairing mode and keep them awake while the network "
            + "is open for joining."
    /// `ui.panel.config.zha.add_device_page.search_again`
    var addDevicePageSearchAgain = "Try again"
    /// `ui.panel.config.zha.device_page.heading`
    var devicePageHeading = "Manage Zigbee device"
    /// `ui.panel.config.zha.device_page.information`
    var devicePageInformation = "Device information"
    /// `ui.panel.config.zha.device_page.ieee`
    var devicePageIeee = "IEEE"
    /// `ui.panel.config.zha.device_page.nwk`
    var devicePageNwk = "NWK"
    /// `ui.panel.config.zha.device_page.src_id`
    var devicePageSrcId = "Source ID"
    /// `ui.panel.config.zha.device_page.bindings_error`
    var devicePageBindingsError = "Failed to load binding options"
    /// `ui.panel.config.zha.device_page.no_bindings`
    var devicePageNoBindings = "No bindable devices or groups were found"
    /// `ui.panel.config.zha.device_page.not_found`
    var devicePageNotFound = "Zigbee device not found"
    /// `ui.panel.config.zha.device_page.tabs.clusters`
    var devicePageTabsClusters = "Clusters"
    /// `ui.panel.config.zha.device_page.tabs.bindings`
    var devicePageTabsBindings = "Bindings"
    /// `ui.panel.config.zha.device_page.tabs.signature`
    var devicePageTabsSignature = "Signature"
    /// `ui.panel.config.zha.device_page.tabs.neighbors`
    var devicePageTabsNeighbors = "Neighbors"
    /// `ui.panel.config.zha.device_page.tab_descriptions.signature`
    var devicePageTabDescriptionsSignature = "View the raw Zigbee signature for this device."
    /// `ui.panel.config.zha.device_page.tab_descriptions.neighbors`
    var devicePageTabDescriptionsNeighbors = "View neighboring Zigbee devices reported by this device."
    /// `ui.panel.config.zha.add_device`
    var addDevice = "Add device"
    /// `ui.panel.config.zha.clusters.header`
    var clustersHeader = "Clusters"
    /// `ui.panel.config.zha.clusters.change_cluster`
    var clustersChangeCluster = "Change cluster"
    /// `ui.panel.config.zha.clusters.cluster_description`: "Endpoint ID: {endpoint} · ID: {id} · Type: {type}"
    var clustersClusterDescription: (String, String, String) -> String = { endpoint, id, type in
        "Endpoint ID: \(endpoint) · ID: \(id) · Type: \(type)"
    }

    /// `ui.panel.config.zha.clusters.load_failed`
    var clustersLoadFailed = "Failed to load clusters"
    /// `ui.panel.config.zha.clusters.no_clusters`
    var clustersNoClusters = "No clusters found"
    /// `ui.panel.config.zha.clusters.tabs.attributes`
    var clustersTabsAttributes = "Attributes"
    /// `ui.panel.config.zha.clusters.tabs.commands`
    var clustersTabsCommands = "Commands"
    /// `ui.panel.config.zha.cluster_attributes.header`
    var clusterAttributesHeader = "Cluster attributes"
    /// `ui.panel.config.zha.cluster_attributes.introduction`
    var clusterAttributesIntroduction = "View and edit cluster attributes."
    /// `ui.panel.config.zha.cluster_attributes.attributes_of_cluster`
    var clusterAttributesAttributesOfCluster = "Attributes of the selected cluster"
    /// `ui.panel.config.zha.cluster_attributes.read_zigbee_attribute`
    var clusterAttributesReadZigbeeAttribute = "Read attribute"
    /// `ui.panel.config.zha.cluster_attributes.write_zigbee_attribute`
    var clusterAttributesWriteZigbeeAttribute = "Write attribute"
    /// `ui.panel.config.zha.cluster_commands.header`
    var clusterCommandsHeader = "Cluster commands"
    /// `ui.panel.config.zha.cluster_commands.introduction`
    var clusterCommandsIntroduction = "View and issue cluster commands."
    /// `ui.panel.config.zha.cluster_commands.commands_of_cluster`
    var clusterCommandsCommandsOfCluster = "Commands of the selected cluster"
    /// `ui.panel.config.zha.cluster_commands.issue_zigbee_command`
    var clusterCommandsIssueZigbeeCommand = "Issue Zigbee command"
    /// `ui.panel.config.zha.cluster_commands.help_command_dropdown`
    var clusterCommandsHelpCommandDropdown = "Select a command to interact with."
    /// `ui.panel.config.zha.device_pairing_card.PAIRED`
    var devicePairingCardPaired = "Device found"
    /// `ui.panel.config.zha.device_pairing_card.PAIRED_status_text`
    var devicePairingCardPairedStatusText = "Starting interview"
    /// `ui.panel.config.zha.device_pairing_card.INTERVIEW_COMPLETE`
    var devicePairingCardInterviewComplete = "Interview complete"
    /// `ui.panel.config.zha.device_pairing_card.INTERVIEW_COMPLETE_status_text`
    var devicePairingCardInterviewCompleteStatusText = "Configuring"
    /// `ui.panel.config.zha.device_pairing_card.CONFIGURED`
    var devicePairingCardConfigured = "Configuration complete"
    /// `ui.panel.config.zha.device_pairing_card.CONFIGURED_status_text`
    var devicePairingCardConfiguredStatusText = "Initializing"
    /// `ui.panel.config.zha.device_pairing_card.INITIALIZED`
    var devicePairingCardInitialized = "Initialization complete"
    /// `ui.panel.config.zha.device_pairing_card.INITIALIZED_status_text`
    var devicePairingCardInitializedStatusText = "The device is ready to use"
    /// `ui.panel.config.zha.network.caption`
    var networkCaption = "Zigbee"
    /// `ui.panel.config.zha.groups.add_group`
    var groupsAddGroup = "Create group"
    /// `ui.panel.config.zha.groups.caption`
    var groupsCaption = "Groups"
    /// `ui.panel.config.zha.groups.groups`
    var groupsGroups = "Groups"
    /// `ui.panel.config.zha.groups.group_id`
    var groupsGroupId = "Group ID"
    /// `ui.panel.config.zha.groups.members`
    var groupsMembers = "Devices"
    /// `ui.panel.config.zha.groups.group_info`
    var groupsGroupInfo = "Group information"
    /// `ui.panel.config.zha.groups.group_details`
    var groupsGroupDetails = "Here are all the details for the selected Zigbee group."
    /// `ui.panel.config.zha.groups.group_not_found`
    var groupsGroupNotFound = "Group not found!"
    /// `ui.panel.config.zha.groups.add_members`
    var groupsAddMembers = "Add devices"
    /// `ui.panel.config.zha.groups.remove_members`
    var groupsRemoveMembers = "Remove devices"
    /// `ui.panel.config.zha.groups.removing_members`
    var groupsRemovingMembers = "Removing devices"
    /// `ui.panel.config.zha.groups.no_members`
    var groupsNoMembers = "This group has no devices"
    /// `ui.panel.config.zha.groups.no_devices_found`
    var groupsNoDevicesFound = "No devices found"
    /// `ui.panel.config.zha.groups.no_devices_to_add`
    var groupsNoDevicesToAdd = "No devices to add"
    /// `ui.panel.config.zha.groups.no_entities`
    var groupsNoEntities = "No entities"
    /// `ui.panel.config.zha.groups.entity_count`: "{count} entity"
    var groupsEntityCount: (Int) -> String = { count in
        "\(count) entity"
    }

    /// `ui.panel.config.zha.groups.entity_count_plural`: "{count} entities"
    var groupsEntityCountPlural: (Int) -> String = { count in
        "\(count) entities"
    }

    /// `ui.panel.config.zha.groups.open_device`
    var groupsOpenDevice = "Open device"
    /// `ui.panel.config.zha.groups.create_group_details`
    var groupsCreateGroupDetails = "Enter the required details to create a new Zigbee group"
    /// `ui.panel.config.zha.groups.group_name_placeholder`
    var groupsGroupNamePlaceholder = "Group name"
    /// `ui.panel.config.zha.groups.group_id_placeholder`
    var groupsGroupIdPlaceholder = "Group ID (optional)"
    /// `ui.panel.config.zha.groups.create_group`
    var groupsCreateGroup = "Create group"
    /// `ui.panel.config.zha.groups.create`
    var groupsCreate = "Create group"
    /// `ui.panel.config.zha.groups.creating_group`
    var groupsCreatingGroup = "Creating group"
    /// `ui.panel.config.zha.groups.delete`
    var groupsDelete = "Delete group"
    /// `ui.panel.config.zha.groups.endpoint`
    var groupsEndpoint = "Endpoint"
    /// `ui.panel.config.zha.groups.associated_entities`
    var groupsAssociatedEntities = "Associated entities"
    /// `ui.panel.config.zha.groups.no_associated_entities`
    var groupsNoAssociatedEntities = "This endpoint has no associated entities"
    /// `ui.panel.config.zha.groups.load_failed`
    var groupsLoadFailed = "An unknown error occurred while loading groups."
    /// `ui.panel.config.zha.visualization.header`
    var visualizationHeader = "Zigbee visualization"
    /// `ui.panel.config.zha.visualization.caption`
    var visualizationCaption = "Visualization"
    /// `ui.panel.config.zha.visualization.refresh_topology`
    var visualizationRefreshTopology = "Refresh topology"
    /// `ui.panel.config.zha.visualization.device`
    var visualizationDevice = "Device"
    /// `ui.panel.config.zha.visualization.device_type`
    var visualizationDeviceType = "Device type"
    /// `ui.panel.config.zha.visualization.device_not_in_db`
    var visualizationDeviceNotInDb = "Device is not in 'zigbee.db'"
    /// `ui.panel.config.zha.visualization.area`
    var visualizationArea = "Area"
    /// `ui.panel.config.zha.visualization.coordinator`
    var visualizationCoordinator = "Coordinator"
    /// `ui.panel.config.zha.visualization.router`
    var visualizationRouter = "Router"
    /// `ui.panel.config.zha.visualization.end_device`
    var visualizationEndDevice = "End device"
    /// `ui.panel.config.zha.visualization.green_power`
    var visualizationGreenPower = "Green Power"
    /// `ui.panel.config.zha.visualization.offline`
    var visualizationOffline = "Offline"
    /// `ui.panel.config.zha.visualization.unknown_parent`
    var visualizationUnknownParent = "Unknown parent"
    /// `ui.panel.config.zha.device_binding.header`
    var deviceBindingHeader = "Device binding"
    /// `ui.panel.config.zha.device_binding.introduction`
    var deviceBindingIntroduction = "Bind this device to another Zigbee device or unbind it."
    /// `ui.panel.config.zha.device_binding.bind`
    var deviceBindingBind = "Bind"
    /// `ui.panel.config.zha.device_binding.unbind`
    var deviceBindingUnbind = "Unbind"
    /// `ui.panel.config.zha.device_binding.picker_label`
    var deviceBindingPickerLabel = "Bindable devices"
    /// `ui.panel.config.zha.group_binding.header`
    var groupBindingHeader = "Group binding"
    /// `ui.panel.config.zha.group_binding.introduction`
    var groupBindingIntroduction = "Bind and unbind groups."
    /// `ui.panel.config.zha.group_binding.group_picker_label`
    var groupBindingGroupPickerLabel = "Bindable groups"
    /// `ui.panel.config.zha.group_binding.group_picker_help`
    var groupBindingGroupPickerHelp = "Select a group to issue a bind command."
    /// `ui.panel.config.zha.group_binding.cluster_selection_help`
    var groupBindingClusterSelectionHelp = "Select clusters to bind to the selected group."
    /// `ui.panel.config.zha.group_binding.bind_button_label`
    var groupBindingBindButtonLabel = "Bind group"
    /// `ui.panel.config.zha.group_binding.unbind_button_label`
    var groupBindingUnbindButtonLabel = "Unbind group"
    /// `ui.panel.config.zha.group_binding.bind_button_help`
    var groupBindingBindButtonHelp = "Bind the selected group to the selected device clusters."
    /// `ui.panel.config.zha.group_binding.unbind_button_help`
    var groupBindingUnbindButtonHelp = "Unbind the selected group from the selected device clusters."
    /// `ui.panel.config.zha.neighbors.name`
    var neighborsName = "Name"
    /// `ui.panel.config.zha.neighbors.lqi`
    var neighborsLqi = "LQI"
    /// `ui.panel.config.zha.neighbors.relationship`
    var neighborsRelationship = "Relationship"
    /// `ui.panel.config.zha.neighbors.depth`
    var neighborsDepth = "Depth"
    /// `ui.panel.config.zha.neighbors.load_failed`
    var neighborsLoadFailed = "Failed to load neighbors"
    /// `ui.panel.config.zha.neighbors.no_neighbors`
    var neighborsNoNeighbors = "No neighbors found"
    /// `ui.panel.config.zha.change_channel_dialog.title`
    var changeChannelDialogTitle = "Change Zigbee channel"
    /// `ui.panel.config.zha.change_channel_dialog.new_channel`
    var changeChannelDialogNewChannel = "New channel"
    /// `ui.panel.config.zha.change_channel_dialog.change_channel`
    var changeChannelDialogChangeChannel = "Change channel"
    /// `ui.panel.config.zha.change_channel_dialog.migration_warning_title`
    var changeChannelDialogMigrationWarningTitle = "Experimental feature"
    /// `ui.panel.config.zha.change_channel_dialog.migration_warning`
    var changeChannelDialogMigrationWarning =
        "Zigbee channel migration is experimental and depends on device support. Some devices may "
            + "not migrate. It can take up to an hour for all supported devices to update."
    /// `ui.panel.config.zha.change_channel_dialog.description`
    var changeChannelDialogDescription =
        "Only change your Zigbee channel after reducing other 2.4 GHz interference, for example by "
            + "using a USB extension cable and keeping the coordinator away from USB 3.0 devices, SSDs, "
            + "and nearby Wi-Fi."
    /// `ui.panel.config.zha.change_channel_dialog.smart_explanation`
    var changeChannelDialogSmartExplanation =
        "Once your setup is optimized, the Smart option is recommended. It scans all Zigbee channels "
            + "and selects the best one, but it only changes the channel once and does not switch automatically "
            + "later."
    /// `ui.panel.config.zha.change_channel_dialog.channel_has_been_changed`
    var changeChannelDialogChannelHasBeenChanged = "Network channel has been changed"
    /// `ui.panel.config.zha.change_channel_dialog.devices_will_rejoin`
    var changeChannelDialogDevicesWillRejoin =
        "Devices will re-join the network over time. This may take a few minutes."
    /// `ui.panel.config.zha.change_channel_dialog.channel_auto`
    var changeChannelDialogChannelAuto = "Smart"

    // MARK: `ui.dialogs.zha_device_info`

    /// `ui.dialogs.zha_device_info.manuf`: "by {manufacturer}"
    var deviceInfoManuf: (String) -> String = { manufacturer in
        "by \(manufacturer)"
    }

    /// `ui.dialogs.zha_device_info.no_area`
    var deviceInfoNoArea = "No area"
    /// `ui.dialogs.zha_device_info.device_signature`
    var deviceInfoDeviceSignature = "Zigbee device signature"
    /// `ui.dialogs.zha_device_info.device_children`
    var deviceInfoDeviceChildren = "Zigbee device children"
    /// `ui.dialogs.zha_device_info.buttons.add`
    var deviceInfoButtonsAdd = "Add devices via this device"
    /// `ui.dialogs.zha_device_info.buttons.remove`
    var deviceInfoButtonsRemove = "Remove"
    /// `ui.dialogs.zha_device_info.buttons.manage`
    var deviceInfoButtonsManage = "Manage Zigbee device"
    /// `ui.dialogs.zha_device_info.buttons.reconfigure`
    var deviceInfoButtonsReconfigure = "Reconfigure"
    /// `ui.dialogs.zha_device_info.buttons.view_network`
    var deviceInfoButtonsViewNetwork = "View network"
    /// `ui.dialogs.zha_device_info.services.reconfigure`
    var deviceInfoServicesReconfigure =
        "Reconfigure ZHA device (heal device). Use this if you are having issues with the device. "
            + "If the device in question is a battery-powered device please ensure it is awake and accepting "
            + "commands when you use this action."
    /// `ui.dialogs.zha_device_info.services.updateDeviceName`
    var deviceInfoServicesUpdateDeviceName = "Set a custom name for this device in the device registry."
    /// `ui.dialogs.zha_device_info.services.remove`
    var deviceInfoServicesRemove = "Remove a device from the Zigbee network."
    /// `ui.dialogs.zha_device_info.services.zigbee_information`
    var deviceInfoServicesZigbeeInformation = "View the Zigbee information for the device."
    /// `ui.dialogs.zha_device_info.confirmations.remove_title`
    var deviceInfoConfirmationsRemoveTitle = "Remove device"
    /// `ui.dialogs.zha_device_info.confirmations.remove_text`
    var deviceInfoConfirmationsRemoveText = "This device will be permanently removed from the Zigbee network."
    /// `ui.dialogs.zha_device_info.quirk`
    var deviceInfoQuirk = "Quirk"
    /// `ui.dialogs.zha_device_info.last_seen`
    var deviceInfoLastSeen = "Last seen"
    /// `ui.dialogs.zha_device_info.power_source`
    var deviceInfoPowerSource = "Power source"
    /// `ui.dialogs.zha_device_info.unknown`
    var deviceInfoUnknown = "Unknown"
    /// `ui.dialogs.zha_device_info.zha_device_card.device_name_placeholder`
    var deviceInfoZhaDeviceCardDeviceNamePlaceholder = "Change device name"

    // MARK: `ui.dialogs.zha_reconfigure_device`

    /// `ui.dialogs.zha_reconfigure_device.heading`
    var reconfigureHeading = "Reconfiguring device"
    /// `ui.dialogs.zha_reconfigure_device.configuring_alt`
    var reconfigureConfiguringAlt = "Configuring"
    /// `ui.dialogs.zha_reconfigure_device.introduction`
    var reconfigureIntroduction =
        "Reconfigure a device on your Zigbee network. Use this feature if your device is not functioning correctly."
    /// `ui.dialogs.zha_reconfigure_device.battery_device_warning`
    var reconfigureBatteryDeviceWarning =
        "You will need to wake battery-powered devices before starting the reconfiguration process. "
            + "Refer to your device's manual for instructions on how to wake the device."
    /// `ui.dialogs.zha_reconfigure_device.run_in_background`
    var reconfigureRunInBackground =
        "You can close this dialog and the reconfiguration will continue in the background."
    /// `ui.dialogs.zha_reconfigure_device.start_reconfiguration`
    var reconfigureStartReconfiguration = "Start reconfiguration"
    /// `ui.dialogs.zha_reconfigure_device.in_progress`
    var reconfigureInProgress = "The device is being reconfigured. This may take some time."
    /// `ui.dialogs.zha_reconfigure_device.configuration_failed`
    var reconfigureConfigurationFailed =
        "The device reconfiguration failed. Additional information may be available in the logs."
    /// `ui.dialogs.zha_reconfigure_device.configuration_complete`
    var reconfigureConfigurationComplete = "Device reconfiguration complete."
    /// `ui.dialogs.zha_reconfigure_device.button_show`
    var reconfigureButtonShow = "Show details"
    /// `ui.dialogs.zha_reconfigure_device.button_hide`
    var reconfigureButtonHide = "Hide details"
    /// `ui.dialogs.zha_reconfigure_device.cluster_header`
    var reconfigureClusterHeader = "Cluster"
    /// `ui.dialogs.zha_reconfigure_device.bind_header`
    var reconfigureBindHeader = "Binding"
    /// `ui.dialogs.zha_reconfigure_device.reporting_header`
    var reconfigureReportingHeader = "Reporting"
    /// `ui.dialogs.zha_reconfigure_device.attribute`
    var reconfigureAttribute = "Attribute"
    /// `ui.dialogs.zha_reconfigure_device.min_max_change`
    var reconfigureMinMaxChange = "min/max/change"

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
