import Foundation
import HADashboardPanelsKit

/// The words of the Matter panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
struct DashboardMatterStrings {
    // MARK: `ui.panel.config.matter`

    /// `ui.panel.config.matter.panel.thread_panel`
    var panelThreadPanel = "Thread settings"
    /// `ui.panel.config.matter.panel.thread_panel_description`
    var panelThreadPanelDescription = "Manage Thread network settings"
    /// `ui.panel.config.matter.panel.add_device`
    var panelAddDevice = "Add device"
    /// `ui.panel.config.matter.panel.status_online`
    var panelStatusOnline = "Online"
    /// `ui.panel.config.matter.panel.status_offline`
    var panelStatusOffline = "Offline"
    /// `ui.panel.config.matter.panel.devices_offline`: "{count} offline"
    var panelDevicesOffline: (Int) -> String = { count in
        "\(count) offline"
    }

    /// `ui.panel.config.matter.panel.my_network_title`
    var panelMyNetworkTitle = "My network"
    /// `ui.panel.config.matter.panel.show_map`
    var panelShowMap = "Show map"
    /// `ui.panel.config.matter.panel.devices`: "{count, plural,\n  one {# device}\n  other {# devices}\n}"
    var panelDevices: (Int) -> String = { count in
        "\(count == 1 ? "\(count) device" : "\(count) devices")"
    }

    /// `ui.panel.config.matter.panel.device_count`: "{count, plural,\n  one {# device}\n  other {# devices}\n}"
    var panelDeviceCount: (Int) -> String = { count in
        "\(count == 1 ? "\(count) device" : "\(count) devices")"
    }

    /// `ui.panel.config.matter.panel.entity_count`: "{count, plural,\n  one {# entity}\n  other {# entities}\n}"
    var panelEntityCount: (Int) -> String = { count in
        "\(count == 1 ? "\(count) entity" : "\(count) entities")"
    }

    /// `ui.panel.config.matter.panel.options_title`
    var panelOptionsTitle = "Options"
    /// `ui.panel.config.matter.panel.options_description`
    var panelOptionsDescription = "Adding devices and network settings"
    /// `ui.panel.config.matter.panel.mobile_app_commisioning`
    var panelMobileAppCommisioning = "Add with Companion app"
    /// `ui.panel.config.matter.panel.mobile_app_commisioning_description`
    var panelMobileAppCommisioningDescription = "Add a device by scanning its setup code"
    /// `ui.panel.config.matter.panel.mobile_app_commisioning_action`
    var panelMobileAppCommisioningAction = "Start"
    /// `ui.panel.config.matter.panel.commission_device`
    var panelCommissionDevice = "Add manually"
    /// `ui.panel.config.matter.panel.commission_device_description`
    var panelCommissionDeviceDescription = "Add a device by entering its setup code"
    /// `ui.panel.config.matter.panel.commission_device_action`
    var panelCommissionDeviceAction = "Add"
    /// `ui.panel.config.matter.panel.add_shared_device`
    var panelAddSharedDevice = "Add shared device"
    /// `ui.panel.config.matter.panel.add_shared_device_description`
    var panelAddSharedDeviceDescription = "Accept a device shared from another controller"
    /// `ui.panel.config.matter.panel.add_shared_device_action`
    var panelAddSharedDeviceAction = "Add"
    /// `ui.panel.config.matter.panel.set_wifi_credentials`
    var panelSetWifiCredentials = "Set Wi-Fi credentials"
    /// `ui.panel.config.matter.panel.set_wifi_credentials_description`
    var panelSetWifiCredentialsDescription = "Set the Wi-Fi credentials for Matter devices"
    /// `ui.panel.config.matter.panel.set_wifi_credentials_action`
    var panelSetWifiCredentialsAction = "Set"
    /// `ui.panel.config.matter.panel.set_thread_credentials`
    var panelSetThreadCredentials = "Set Thread credentials"
    /// `ui.panel.config.matter.panel.set_thread_credentials_description`
    var panelSetThreadCredentialsDescription = "Set the Active Operational Dataset for Matter devices"
    /// `ui.panel.config.matter.panel.set_thread_credentials_action`
    var panelSetThreadCredentialsAction = "Set"
    /// `ui.panel.config.matter.panel.prompts.network_name.title`
    var panelPromptsNetworkNameTitle = "Network name"
    /// `ui.panel.config.matter.panel.prompts.network_name.input_label`
    var panelPromptsNetworkNameInputLabel = "Network name"
    /// `ui.panel.config.matter.panel.prompts.network_name.confirm`
    var panelPromptsNetworkNameConfirm = "Continue"
    /// `ui.panel.config.matter.panel.prompts.passcode.title`
    var panelPromptsPasscodeTitle = "Passcode"
    /// `ui.panel.config.matter.panel.prompts.passcode.input_label`
    var panelPromptsPasscodeInputLabel = "Code"
    /// `ui.panel.config.matter.panel.prompts.passcode.confirm`
    var panelPromptsPasscodeConfirm = "Set Wi-Fi"
    /// `ui.panel.config.matter.panel.prompts.commission_device.title`
    var panelPromptsCommissionDeviceTitle = "Add device"
    /// `ui.panel.config.matter.panel.prompts.commission_device.input_label`
    var panelPromptsCommissionDeviceInputLabel = "Code"
    /// `ui.panel.config.matter.panel.prompts.commission_device.confirm`
    var panelPromptsCommissionDeviceConfirm = "Add"
    /// `ui.panel.config.matter.panel.prompts.add_shared_device.title`
    var panelPromptsAddSharedDeviceTitle = "Add shared device"
    /// `ui.panel.config.matter.panel.prompts.add_shared_device.input_label`
    var panelPromptsAddSharedDeviceInputLabel = "PIN"
    /// `ui.panel.config.matter.panel.prompts.add_shared_device.confirm`
    var panelPromptsAddSharedDeviceConfirm = "Accept device"
    /// `ui.panel.config.matter.panel.prompts.set_thread.title`
    var panelPromptsSetThreadTitle = "Set Thread credentials"
    /// `ui.panel.config.matter.panel.prompts.set_thread.input_label`
    var panelPromptsSetThreadInputLabel = "Active Operational Dataset (TLV)"
    /// `ui.panel.config.matter.panel.prompts.set_thread.confirm`
    var panelPromptsSetThreadConfirm = "Set Thread"
    /// `ui.panel.config.matter.visualization.header`
    var visualizationHeader = "Network visualization"
    /// `ui.panel.config.matter.visualization.refresh_topology`
    var visualizationRefreshTopology = "Refresh topology"
    /// `ui.panel.config.matter.visualization.border_router`
    var visualizationBorderRouter = "Border router"
    /// `ui.panel.config.matter.visualization.router`
    var visualizationRouter = "Router"
    /// `ui.panel.config.matter.visualization.end_device`
    var visualizationEndDevice = "End device"
    /// `ui.panel.config.matter.visualization.wifi_ap`
    var visualizationWifiAp = "Wi-Fi access point"
    /// `ui.panel.config.matter.visualization.offline`
    var visualizationOffline = "Offline"
    /// `ui.panel.config.matter.visualization.online`
    var visualizationOnline = "Online"
    /// `ui.panel.config.matter.visualization.unknown_device`
    var visualizationUnknownDevice = "Unknown device"
    /// `ui.panel.config.matter.visualization.unknown_devices`
    var visualizationUnknownDevices = "Unknown devices"
    /// `ui.panel.config.matter.visualization.bridged`
    var visualizationBridged = "Bridged"
    /// `ui.panel.config.matter.visualization.bridged_device`
    var visualizationBridgedDevice = "Bridged device"
    /// `ui.panel.config.matter.visualization.bridged_devices`
    var visualizationBridgedDevices = "Bridged devices"
    /// `ui.panel.config.matter.visualization.show_bridged_devices`
    var visualizationShowBridgedDevices = "Select to show the bridged devices"
    /// `ui.panel.config.matter.visualization.hide_bridged_devices`
    var visualizationHideBridgedDevices = "Select to hide the bridged devices"
    /// `ui.panel.config.matter.visualization.bridged_by`
    var visualizationBridgedBy = "Connected via"
    /// `ui.panel.config.matter.visualization.node`: "Node {node_id}"
    var visualizationNode: (String) -> String = { nodeId in
        "Node \(nodeId)"
    }

    /// `ui.panel.config.matter.visualization.node_id`
    var visualizationNodeId = "Node ID"
    /// `ui.panel.config.matter.visualization.network`
    var visualizationNetwork = "Network"
    /// `ui.panel.config.matter.visualization.role`
    var visualizationRole = "Role"
    /// `ui.panel.config.matter.visualization.status`
    var visualizationStatus = "Status"
    /// `ui.panel.config.matter.visualization.manufacturer`
    var visualizationManufacturer = "Manufacturer"
    /// `ui.panel.config.matter.visualization.model`
    var visualizationModel = "Model"
    /// `ui.panel.config.matter.visualization.area`
    var visualizationArea = "Area"
    /// `ui.panel.config.matter.visualization.last_seen`
    var visualizationLastSeen = "Last seen"
    /// `ui.panel.config.matter.visualization.via_route_table`
    var visualizationViaRouteTable = "Learned from routing table"
    /// `ui.panel.config.matter.visualization.empty`
    var visualizationEmpty = "No network topology data is available yet."
    /// `ui.panel.config.matter.visualization.not_supported`
    var visualizationNotSupported =
        "The connected Matter server does not support network topology. Update your Matter server "
            + "to use this feature."
    /// `ui.panel.config.matter.visualization.error_loading`: "Failed to load the network topology: {error}"
    var visualizationErrorLoading: (String) -> String = { error in
        "Failed to load the network topology: \(error)"
    }

    /// `ui.panel.config.matter.visualization.strength.strong`
    var visualizationStrengthStrong = "Strong"
    /// `ui.panel.config.matter.visualization.strength.medium`
    var visualizationStrengthMedium = "Medium"
    /// `ui.panel.config.matter.visualization.strength.weak`
    var visualizationStrengthWeak = "Weak"
    /// `ui.panel.config.matter.visualization.strength.none`
    var visualizationStrengthNone = "None"
    /// `ui.panel.config.matter.visualization.strength.unknown`
    var visualizationStrengthUnknown = "Unknown"
    /// `ui.panel.config.matter.visualization.roles.leader`
    var visualizationRolesLeader = "Leader"
    /// `ui.panel.config.matter.visualization.roles.router`
    var visualizationRolesRouter = "Router"
    /// `ui.panel.config.matter.visualization.roles.reed`
    var visualizationRolesReed = "Router-eligible end device"
    /// `ui.panel.config.matter.visualization.roles.end_device`
    var visualizationRolesEndDevice = "End device"
    /// `ui.panel.config.matter.visualization.roles.sleepy_end_device`
    var visualizationRolesSleepyEndDevice = "Sleepy end device"
    /// `ui.panel.config.matter.visualization.roles.unassigned`
    var visualizationRolesUnassigned = "Unassigned"
    /// `ui.panel.config.matter.visualization.roles.station`
    var visualizationRolesStation = "Station"
    /// `ui.panel.config.matter.visualization.roles.ap`
    var visualizationRolesAp = "Access point"
    /// `ui.panel.config.matter.network_type.thread`
    var networkTypeThread = "Thread"
    /// `ui.panel.config.matter.network_type.wifi`
    var networkTypeWifi = "Wi-Fi"
    /// `ui.panel.config.matter.network_type.ethernet`
    var networkTypeEthernet = "Ethernet"
    /// `ui.panel.config.matter.network_type.unknown`
    var networkTypeUnknown = "Unknown"
    /// `ui.panel.config.matter.node_type.end_device`
    var nodeTypeEndDevice = "End device"
    /// `ui.panel.config.matter.node_type.sleepy_end_device`
    var nodeTypeSleepyEndDevice = "Sleepy end device"
    /// `ui.panel.config.matter.node_type.routing_end_device`
    var nodeTypeRoutingEndDevice = "Routing end device"
    /// `ui.panel.config.matter.node_type.bridge`
    var nodeTypeBridge = "Bridge"
    /// `ui.panel.config.matter.node_type.unknown`
    var nodeTypeUnknown = "Unknown"
    /// `ui.panel.config.matter.device_info.matter_info`
    var deviceInfoMatterInfo = "Matter info"
    /// `ui.panel.config.matter.device_info.node_id`
    var deviceInfoNodeId = "Node ID"
    /// `ui.panel.config.matter.device_info.network_type`
    var deviceInfoNetworkType = "Network type"
    /// `ui.panel.config.matter.device_info.node_type`
    var deviceInfoNodeType = "Device type"
    /// `ui.panel.config.matter.device_info.network_name`
    var deviceInfoNetworkName = "Network name"
    /// `ui.panel.config.matter.device_info.ip_adresses`
    var deviceInfoIpAdresses = "IP address(es)"
    /// `ui.panel.config.matter.device_info.mac_address`
    var deviceInfoMacAddress = "MAC address"
    /// `ui.panel.config.matter.device_info.available`
    var deviceInfoAvailable = "Available?"
    /// `ui.panel.config.matter.device_actions.reinterview_device`
    var deviceActionsReinterviewDevice = "Re-interview device"
    /// `ui.panel.config.matter.device_actions.ping_device`
    var deviceActionsPingDevice = "Ping device"
    /// `ui.panel.config.matter.device_actions.open_commissioning_window`
    var deviceActionsOpenCommissioningWindow = "Share device"
    /// `ui.panel.config.matter.device_actions.manage_fabrics`
    var deviceActionsManageFabrics = "Manage fabrics"
    /// `ui.panel.config.matter.device_actions.manage_lock`
    var deviceActionsManageLock = "Manage access"
    /// `ui.panel.config.matter.device_actions.view_thread_network`
    var deviceActionsViewThreadNetwork = "View Thread network"
    /// `ui.panel.config.matter.manage_fabrics.title`
    var manageFabricsTitle = "Connected fabrics"
    /// `ui.panel.config.matter.manage_fabrics.fabrics`
    var manageFabricsFabrics = "Manage the fabrics that have access to this device."
    /// `ui.panel.config.matter.manage_fabrics.remove_fabric_confirm_header`: "Remove {fabric} fabric from device?"
    var manageFabricsRemoveFabricConfirmHeader: (String) -> String = { fabric in
        "Remove \(fabric) fabric from device?"
    }

    /// `ui.panel.config.matter.manage_fabrics.remove_fabric_confirm_text`
    var manageFabricsRemoveFabricConfirmText: (String) -> String = { fabric in
        "Are you sure you want to remove \(fabric) from the device? You will not be able to control/access "
            + "the device from that ecosystem/fabric after this action!"
    }

    /// `ui.panel.config.matter.manage_fabrics.remove_fabric_failed_header`: "Remove {fabric} fabric failed"
    var manageFabricsRemoveFabricFailedHeader: (String) -> String = { fabric in
        "Remove \(fabric) fabric failed"
    }

    /// `ui.panel.config.matter.manage_fabrics.remove_fabric_failed_text`
    var manageFabricsRemoveFabricFailedText =
        "The action did not succeed, check the logs for more information."
    /// `ui.panel.config.matter.reinterview_node.title`
    var reinterviewNodeTitle = "Re-interview a Matter device"
    /// `ui.panel.config.matter.reinterview_node.introduction`
    var reinterviewNodeIntroduction =
        "Perform a full re-interview of a Matter device. Use this feature only if your device has "
            + "missing or incorrect functionality."
    /// `ui.panel.config.matter.reinterview_node.battery_device_warning`
    var reinterviewNodeBatteryDeviceWarning =
        "You will need to wake battery-powered devices before starting the re-interview. Refer to "
            + "your device's manual for instructions on how to wake the device."
    /// `ui.panel.config.matter.reinterview_node.run_in_background`
    var reinterviewNodeRunInBackground =
        "You can close this dialog and the interview will continue in the background."
    /// `ui.panel.config.matter.reinterview_node.start_reinterview`
    var reinterviewNodeStartReinterview = "Start re-interview"
    /// `ui.panel.config.matter.reinterview_node.in_progress`
    var reinterviewNodeInProgress = "The device is being interviewed. This may take some time."
    /// `ui.panel.config.matter.reinterview_node.interview_failed`
    var reinterviewNodeInterviewFailed =
        "The device interview failed. Additional information may be available in the logs."
    /// `ui.panel.config.matter.reinterview_node.interview_complete`
    var reinterviewNodeInterviewComplete = "Device interview complete."
    /// `ui.panel.config.matter.ping_node.title`
    var pingNodeTitle = "Ping a Matter device"
    /// `ui.panel.config.matter.ping_node.introduction`
    var pingNodeIntroduction =
        "This performs a (server-side) ping of your Matter device on all its (known) IP addresses."
    /// `ui.panel.config.matter.ping_node.battery_device_warning`
    var pingNodeBatteryDeviceWarning =
        "Note that especially for battery-powered devices this can take a while. You may need to "
            + "wake up battery-powered devices before starting the pinging to speed up the process. Refer "
            + "to your device's manual for instructions on how to wake the device."
    /// `ui.panel.config.matter.ping_node.start_ping`
    var pingNodeStartPing = "Start ping"
    /// `ui.panel.config.matter.ping_node.in_progress`
    var pingNodeInProgress = "The device is being pinged. This may take some time."
    /// `ui.panel.config.matter.ping_node.ping_failed`
    var pingNodePingFailed = "The device ping failed. Additional information may be available in the logs."
    /// `ui.panel.config.matter.ping_node.ping_complete`
    var pingNodePingComplete = "Ping device complete."
    /// `ui.panel.config.matter.ping_node.no_ip_found`
    var pingNodeNoIpFound = "The device ping failed. No IP addresses found for this device."
    /// `ui.panel.config.matter.open_commissioning_window.title`
    var openCommissioningWindowTitle = "Share device"
    /// `ui.panel.config.matter.open_commissioning_window.description`
    var openCommissioningWindowDescription: (String) -> String = { startCommissioning in
        "To continue, select \(startCommissioning). Home Assistant will then put your device in commissioning "
            + "mode, allowing it to pair with another Matter controller."
    }

    /// `ui.panel.config.matter.open_commissioning_window.prevent_misuse_description`
    var openCommissioningWindowPreventMisuseDescription =
        "Note: Do not press the physical setup button on the device as this will reset it."
    /// `ui.panel.config.matter.open_commissioning_window.start_commissioning`
    var openCommissioningWindowStartCommissioning = "Share device"
    /// `ui.panel.config.matter.open_commissioning_window.in_progress`
    var openCommissioningWindowInProgress = "We're communicating with the device. This may take some time."
    /// `ui.panel.config.matter.open_commissioning_window.failed`
    var openCommissioningWindowFailed =
        "The command failed. Additional information may be available in the logs."
    /// `ui.panel.config.matter.open_commissioning_window.success`
    var openCommissioningWindowSuccess = "Your device is ready to be added to another Matter platform."
    /// `ui.panel.config.matter.open_commissioning_window.scan_code`
    var openCommissioningWindowScanCode =
        "With their app, scan the QR code or enter the sharing code below to finish setup."
    /// `ui.panel.config.matter.open_commissioning_window.scan_code_add_to_apple_home`
    var openCommissioningWindowScanCodeAddToAppleHome: (String) -> String = { button in
        "If you use Apple Home on this device, select \"\(button)\". Otherwise, scan the QR code "
            + "or enter the sharing code below in the other app to finish setup."
    }

    /// `ui.panel.config.matter.open_commissioning_window.scan_code_share_with_app`
    var openCommissioningWindowScanCodeShareWithApp: (String) -> String = { button in
        "If the other app, such as Google Home, is on this device, select \"\(button)\". Otherwise, "
            + "scan the QR code or enter the sharing code below in that app to finish setup."
    }

    /// `ui.panel.config.matter.open_commissioning_window.copy_code`
    var openCommissioningWindowCopyCode = "Copy code"
    /// `ui.panel.config.matter.open_commissioning_window.add_to_apple_home`
    var openCommissioningWindowAddToAppleHome = "Add to Apple Home"
    /// `ui.panel.config.matter.open_commissioning_window.share_with_app`
    var openCommissioningWindowShareWithApp = "Share with app"
    /// `ui.panel.config.matter.open_commissioning_window.share_failed`
    var openCommissioningWindowShareFailed =
        "Couldn't share the device. Try again, or close this dialog to get a new code."
    /// `ui.panel.config.matter.open_commissioning_window.share_expired`
    var openCommissioningWindowShareExpired = "This code has expired."
    /// `ui.panel.config.matter.open_commissioning_window.new_code`
    var openCommissioningWindowNewCode = "Get new code"
    /// `ui.panel.config.matter.lock.manage`
    var lockManage = "Manage access"
    /// `ui.panel.config.matter.lock.dialog_title`
    var lockDialogTitle = "Manage access"
    /// `ui.panel.config.matter.lock.users.title`
    var lockUsersTitle = "Users"
    /// `ui.panel.config.matter.lock.users.add`
    var lockUsersAdd = "Add user"
    /// `ui.panel.config.matter.lock.users.edit`
    var lockUsersEdit = "Edit user"
    /// `ui.panel.config.matter.lock.users.delete`
    var lockUsersDelete = "Delete user"
    /// `ui.panel.config.matter.lock.users.name`
    var lockUsersName = "Name"
    /// `ui.panel.config.matter.lock.users.status`
    var lockUsersStatus = "Status"
    /// `ui.panel.config.matter.lock.users.type`
    var lockUsersType = "Type"
    /// `ui.panel.config.matter.lock.users.credential_rule`
    var lockUsersCredentialRule = "Credential rule"
    /// `ui.panel.config.matter.lock.users.credentials`
    var lockUsersCredentials = "Credentials"
    /// `ui.panel.config.matter.lock.users.no_users`
    var lockUsersNoUsers = "No users configured"
    /// `ui.panel.config.matter.lock.users.user_status.available`
    var lockUsersUserStatusAvailable = "Available"
    /// `ui.panel.config.matter.lock.users.user_status.occupied_enabled`
    var lockUsersUserStatusOccupiedEnabled = "Enabled"
    /// `ui.panel.config.matter.lock.users.user_status.occupied_disabled`
    var lockUsersUserStatusOccupiedDisabled = "Disabled"
    /// `ui.panel.config.matter.lock.users.user_type.unrestricted_user`
    var lockUsersUserTypeUnrestrictedUser = "Unrestricted"
    /// `ui.panel.config.matter.lock.users.user_type.year_day_schedule_user`
    var lockUsersUserTypeYearDayScheduleUser = "Day-of-the-year schedule"
    /// `ui.panel.config.matter.lock.users.user_type.week_day_schedule_user`
    var lockUsersUserTypeWeekDayScheduleUser = "Day-of-the-week schedule"
    /// `ui.panel.config.matter.lock.users.user_type.programming_user`
    var lockUsersUserTypeProgrammingUser = "Programming"
    /// `ui.panel.config.matter.lock.users.user_type.non_access_user`
    var lockUsersUserTypeNonAccessUser = "Non-access"
    /// `ui.panel.config.matter.lock.users.user_type.forced_user`
    var lockUsersUserTypeForcedUser = "Forced"
    /// `ui.panel.config.matter.lock.users.user_type.disposable_user`
    var lockUsersUserTypeDisposableUser = "Disposable"
    /// `ui.panel.config.matter.lock.users.user_type.expiring_user`
    var lockUsersUserTypeExpiringUser = "Expiring"
    /// `ui.panel.config.matter.lock.users.user_type.schedule_restricted_user`
    var lockUsersUserTypeScheduleRestrictedUser = "Schedule-restricted"
    /// `ui.panel.config.matter.lock.users.user_type.remote_only_user`
    var lockUsersUserTypeRemoteOnlyUser = "Remote-only"
    /// `ui.panel.config.matter.lock.users.credential_rules.single`
    var lockUsersCredentialRulesSingle = "Single credential"
    /// `ui.panel.config.matter.lock.users.credential_rules.dual`
    var lockUsersCredentialRulesDual = "Dual credentials"
    /// `ui.panel.config.matter.lock.users.credential_rules.tri`
    var lockUsersCredentialRulesTri = "Triple credentials"
    /// `ui.panel.config.matter.lock.users.user_types.unrestricted_user.label`
    var lockUsersUserTypesUnrestrictedUserLabel = "Full access"
    /// `ui.panel.config.matter.lock.users.user_types.unrestricted_user.description`
    var lockUsersUserTypesUnrestrictedUserDescription = "Can lock/unlock anytime, 24/7"
    /// `ui.panel.config.matter.lock.users.user_types.disposable_user.label`
    var lockUsersUserTypesDisposableUserLabel = "One-time access"
    /// `ui.panel.config.matter.lock.users.user_types.disposable_user.description`
    var lockUsersUserTypesDisposableUserDescription = "Code works once, then is deleted"
    /// `ui.panel.config.matter.lock.credentials.add`
    var lockCredentialsAdd = "Add credential"
    /// `ui.panel.config.matter.lock.credentials.edit`
    var lockCredentialsEdit = "Edit credential"
    /// `ui.panel.config.matter.lock.credentials.delete`
    var lockCredentialsDelete = "Delete credential"
    /// `ui.panel.config.matter.lock.credentials.type`
    var lockCredentialsType = "Type"
    /// `ui.panel.config.matter.lock.credentials.data`
    var lockCredentialsData = "PIN code"
    /// `ui.panel.config.matter.lock.credentials.pin`
    var lockCredentialsPin = "PIN"
    /// `ui.panel.config.matter.lock.credentials.types.pin`
    var lockCredentialsTypesPin = "PIN code"
    /// `ui.panel.config.matter.lock.credentials.types.rfid`
    var lockCredentialsTypesRfid = "RFID"
    /// `ui.panel.config.matter.lock.credentials.types.fingerprint`
    var lockCredentialsTypesFingerprint = "Fingerprint"
    /// `ui.panel.config.matter.lock.credentials.types.finger_vein`
    var lockCredentialsTypesFingerVein = "Finger vein"
    /// `ui.panel.config.matter.lock.credentials.types.face`
    var lockCredentialsTypesFace = "Face"
    /// `ui.panel.config.matter.lock.credentials.types.aliro_credential`
    var lockCredentialsTypesAliroCredential = "Aliro credential"
    /// `ui.panel.config.matter.lock.credentials.types.aliro_evictable`
    var lockCredentialsTypesAliroEvictable = "Aliro evictable"
    /// `ui.panel.config.matter.lock.credentials.types.aliro_non_evictable`
    var lockCredentialsTypesAliroNonEvictable = "Aliro non-evictable"
    /// `ui.panel.config.matter.lock.events.title`
    var lockEventsTitle = "Recent lock events"
    /// `ui.panel.config.matter.lock.events.types.lock`
    var lockEventsTypesLock = "Locked"
    /// `ui.panel.config.matter.lock.events.types.unlock`
    var lockEventsTypesUnlock = "Unlocked"
    /// `ui.panel.config.matter.lock.events.types.lock_jammed`
    var lockEventsTypesLockJammed = "Lock jammed"
    /// `ui.panel.config.matter.lock.events.types.lock_failure`
    var lockEventsTypesLockFailure = "Lock failure"
    /// `ui.panel.config.matter.lock.events.types.invalid_pin`
    var lockEventsTypesInvalidPin = "Invalid PIN"
    /// `ui.panel.config.matter.lock.events.sources.manual`
    var lockEventsSourcesManual = "Manual"
    /// `ui.panel.config.matter.lock.events.sources.pin`
    var lockEventsSourcesPin = "PIN"
    /// `ui.panel.config.matter.lock.events.sources.remote`
    var lockEventsSourcesRemote = "Remote"
    /// `ui.panel.config.matter.lock.events.sources.auto`
    var lockEventsSourcesAuto = "Auto"
    /// `ui.panel.config.matter.lock.events.no_events`
    var lockEventsNoEvents = "No recent events"
    /// `ui.panel.config.matter.lock.errors.load_failed`
    var lockErrorsLoadFailed = "Failed to load lock information"
    /// `ui.panel.config.matter.lock.errors.save_failed`
    var lockErrorsSaveFailed = "Failed to save changes"
    /// `ui.panel.config.matter.lock.errors.not_supported`
    var lockErrorsNotSupported = "This feature is not supported by your lock"
    /// `ui.panel.config.matter.lock.errors.no_user_management`
    var lockErrorsNoUserManagement =
        "This lock does not support user management. Users and credentials cannot be managed here."
    /// `ui.panel.config.matter.lock.errors.pin_not_supported`
    var lockErrorsPinNotSupported =
        "This lock does not support PIN codes. You can still view and manage existing users."
    /// `ui.panel.config.matter.lock.errors.no_credential_types_supported`
    var lockErrorsNoCredentialTypesSupported =
        "This lock does not support any credential types that can be managed here. You can still "
            + "view existing users."
    /// `ui.panel.config.matter.lock.errors.learn_more`
    var lockErrorsLearnMore = "Learn more about lock management"
    /// `ui.panel.config.matter.lock.errors.user_not_found`
    var lockErrorsUserNotFound = "User not found"
    /// `ui.panel.config.matter.lock.errors.name_required`
    var lockErrorsNameRequired = "Please enter a name for this user."
    /// `ui.panel.config.matter.lock.errors.pin_required`
    var lockErrorsPinRequired = "Please enter a PIN code."
    /// `ui.panel.config.matter.lock.errors.pin_length`: "PIN code must be {min}-{max} digits."
    var lockErrorsPinLength: (String, String) -> String = { min, max in
        "PIN code must be \(min)-\(max) digits."
    }

    /// `ui.panel.config.matter.lock.errors.pin_digits_only`
    var lockErrorsPinDigitsOnly = "PIN code must contain only numbers."
    /// `ui.panel.config.matter.lock.errors.pin_placeholder`: "{min}-{max} digits"
    var lockErrorsPinPlaceholder: (String, String) -> String = { min, max in
        "\(min)-\(max) digits"
    }

    /// `ui.panel.config.matter.lock.confirm_delete_user`
    var lockConfirmDeleteUser: (String) -> String = { name in
        "Are you sure you want to delete user \(name)? All credentials for this user will also be "
            + "deleted."
    }

    /// `ui.panel.config.matter.lock.confirm_delete_credential`
    var lockConfirmDeleteCredential = "Are you sure you want to delete this credential?"

    // MARK: `ui.dialogs.matter-add-device`

    /// `ui.dialogs.matter-add-device.add_device`
    var addDeviceAddDevice = "Add device"
    /// `ui.dialogs.matter-add-device.add_device_failed`
    var addDeviceAddDeviceFailed = "Failed to add the device"
    /// `ui.dialogs.matter-add-device.commissioning.header`
    var addDeviceCommissioningHeader = "Add Matter device"
    /// `ui.dialogs.matter-add-device.commissioning.note`
    var addDeviceCommissioningNote = "Adding the device, this may take a minute or two."
    /// `ui.dialogs.matter-add-device.main.header`
    var addDeviceMainHeader = "Add Matter device"
    /// `ui.dialogs.matter-add-device.main.question`
    var addDeviceMainQuestion = "Is your device already added to another Matter controller?"
    /// `ui.dialogs.matter-add-device.main.answer_new`
    var addDeviceMainAnswerNew = "No. It’s new."
    /// `ui.dialogs.matter-add-device.main.answer_new_description`
    var addDeviceMainAnswerNewDescription = "My device is brand new or factory reset."
    /// `ui.dialogs.matter-add-device.main.answer_existing`
    var addDeviceMainAnswerExisting = "Yes. It’s already in use."
    /// `ui.dialogs.matter-add-device.main.answer_existing_description`
    var addDeviceMainAnswerExistingDescription = "My device is connected to another controller."
    /// `ui.dialogs.matter-add-device.new.header`
    var addDeviceNewHeader = "Add Matter device"
    /// `ui.dialogs.matter-add-device.new.note`
    var addDeviceNewNote =
        "You need to use the Home Assistant Companion app on your mobile phone to add Matter devices."
    /// `ui.dialogs.matter-add-device.new.download_app`
    var addDeviceNewDownloadApp =
        "Install it from the Google Play Store or the App Store if you don't have it. If you're already "
            + "using the iOS app, make sure your iPhone or iPad is running iOS 16 or newer."
    /// `ui.dialogs.matter-add-device.new.playstore`
    var addDeviceNewPlaystore = "Get it on Google Play"
    /// `ui.dialogs.matter-add-device.new.appstore`
    var addDeviceNewAppstore = "Download on the App Store"
    /// `ui.dialogs.matter-add-device.existing.header`
    var addDeviceExistingHeader = "Add Matter device"
    /// `ui.dialogs.matter-add-device.existing.question`
    var addDeviceExistingQuestion = "Which controller is it connected to?"
    /// `ui.dialogs.matter-add-device.existing.answer_google_home`
    var addDeviceExistingAnswerGoogleHome = "Google Home"
    /// `ui.dialogs.matter-add-device.existing.answer_apple_home`
    var addDeviceExistingAnswerAppleHome = "Apple Home"
    /// `ui.dialogs.matter-add-device.existing.answer_generic`
    var addDeviceExistingAnswerGeneric = "Other controllers"
    /// `ui.dialogs.matter-add-device.google_home.header`
    var addDeviceGoogleHomeHeader = "Share from Google Home"
    /// `ui.dialogs.matter-add-device.google_home.step_1`
    var addDeviceGoogleHomeStep1 =
        "Find your device in the Google Home app. Tap the gear icon to open the device settings, "
            + "then tap on Device information."
    /// `ui.dialogs.matter-add-device.google_home.step_2`: "Tap {linked_matter_apps_services}."
    var addDeviceGoogleHomeStep2: (String) -> String = { linkedMatterAppsServices in
        "Tap \(linkedMatterAppsServices)."
    }

    /// `ui.dialogs.matter-add-device.google_home.step_3`: "Tap {link_apps_services} and choose {home_assistant} from
    /// the list."
    var addDeviceGoogleHomeStep3: (String, String) -> String = { linkAppsServices, homeAssistant in
        "Tap \(linkAppsServices) and choose \(homeAssistant) from the list."
    }

    /// `ui.dialogs.matter-add-device.google_home.linked_matter_apps_services`
    var addDeviceGoogleHomeLinkedMatterAppsServices = "Linked Matter apps and services"
    /// `ui.dialogs.matter-add-device.google_home.link_apps_services`
    var addDeviceGoogleHomeLinkAppsServices = "Link apps and services"
    /// `ui.dialogs.matter-add-device.google_home.no_home_assistant`
    var addDeviceGoogleHomeNoHomeAssistant = "I can't find Home Assistant on the list"
    /// `ui.dialogs.matter-add-device.google_home.redirect`
    var addDeviceGoogleHomeRedirect =
        "You are redirected to the Home Assistant app. Please follow the instructions."
    /// `ui.dialogs.matter-add-device.google_home_fallback.header`
    var addDeviceGoogleHomeFallbackHeader = "Copy pairing code"
    /// `ui.dialogs.matter-add-device.google_home_fallback.step_1`
    var addDeviceGoogleHomeFallbackStep1 =
        "Find your device in the Google Home app. Tap the gear icon to open the device settings, "
            + "then tap on Device information."
    /// `ui.dialogs.matter-add-device.google_home_fallback.step_2`: "Tap {linked_matter_apps_services}."
    var addDeviceGoogleHomeFallbackStep2: (String) -> String = { linkedMatterAppsServices in
        "Tap \(linkedMatterAppsServices)."
    }

    /// `ui.dialogs.matter-add-device.google_home_fallback.step_3`: "Tap {link_apps_services} and choose
    /// {use_pairing_code} from the list"
    var addDeviceGoogleHomeFallbackStep3: (String, String) -> String = { linkAppsServices, usePairingCode in
        "Tap \(linkAppsServices) and choose \(usePairingCode) from the list"
    }

    /// `ui.dialogs.matter-add-device.google_home_fallback.linked_matter_apps_services`
    var addDeviceGoogleHomeFallbackLinkedMatterAppsServices = "Linked Matter apps and services"
    /// `ui.dialogs.matter-add-device.google_home_fallback.link_apps_services`
    var addDeviceGoogleHomeFallbackLinkAppsServices = "Link apps and services"
    /// `ui.dialogs.matter-add-device.google_home_fallback.use_pairing_code`
    var addDeviceGoogleHomeFallbackUsePairingCode = "Use Pairing Code"
    /// `ui.dialogs.matter-add-device.google_home_fallback.pairing_code`
    var addDeviceGoogleHomeFallbackPairingCode = "Pairing code"
    /// `ui.dialogs.matter-add-device.google_home_fallback.code_instructions`
    var addDeviceGoogleHomeFallbackCodeInstructions =
        "Paste the code you just received from the other controller."
    /// `ui.dialogs.matter-add-device.apple_home.header`
    var addDeviceAppleHomeHeader = "Copy setup code"
    /// `ui.dialogs.matter-add-device.apple_home.step_1`: "Find your device in Apple Home and open
    /// {accessory_settings}."
    var addDeviceAppleHomeStep1: (String) -> String = { accessorySettings in
        "Find your device in Apple Home and open \(accessorySettings)."
    }

    /// `ui.dialogs.matter-add-device.apple_home.step_2`: "Scroll all the way down and tap {turn_on_pairing_mode}."
    var addDeviceAppleHomeStep2: (String) -> String = { turnOnPairingMode in
        "Scroll all the way down and tap \(turnOnPairingMode)."
    }

    /// `ui.dialogs.matter-add-device.apple_home.step_3`
    var addDeviceAppleHomeStep3 = "You now see the setup code."
    /// `ui.dialogs.matter-add-device.apple_home.accessory_settings`
    var addDeviceAppleHomeAccessorySettings = "Accessory Settings"
    /// `ui.dialogs.matter-add-device.apple_home.turn_on_pairing_mode`
    var addDeviceAppleHomeTurnOnPairingMode = "Turn On Pairing Mode"
    /// `ui.dialogs.matter-add-device.apple_home.setup_code`
    var addDeviceAppleHomeSetupCode = "Setup code"
    /// `ui.dialogs.matter-add-device.apple_home.code_instructions`
    var addDeviceAppleHomeCodeInstructions = "Paste the code you just received from the other controller."
    /// `ui.dialogs.matter-add-device.generic.header`
    var addDeviceGenericHeader = "Enter setup code"
    /// `ui.dialogs.matter-add-device.generic.code_instructions`
    var addDeviceGenericCodeInstructions =
        "Search for the sharing mode in the app of your controller, and activate it. You will get "
            + "a setup code, enter that below."
    /// `ui.dialogs.matter-add-device.generic.setup_code`
    var addDeviceGenericSetupCode = "Setup code"
    /// `ui.dialogs.matter-add-device.device_added.header`
    var addDeviceDeviceAddedHeader = "Device added"
    /// `ui.dialogs.matter-add-device.device_added.finish`
    var addDeviceDeviceAddedFinish = "Finish"
    /// `ui.dialogs.matter-add-device.device_added.skip`
    var addDeviceDeviceAddedSkip = "Skip and finish"
    init() {}
}
