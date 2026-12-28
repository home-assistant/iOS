import Foundation
import HADashboardPanelsKit

/// The words of the Bluetooth panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them.
///
/// The English is the frontend's (`src/translations/en.json`), key by key, under
/// `ui.panel.config.bluetooth` unless a key says otherwise.
struct DashboardBluetoothStrings {
    /// `title`
    var title = "Bluetooth"
    /// `adapters_count`: "{count} {count, plural, one {adapter} other {adapters}}"
    var adaptersCount: (Int) -> String = { "\($0) \($0 == 1 ? "adapter" : "adapters")" }
    /// `connections_count`
    var connectionsCount: (Int) -> String = { "\($0) \($0 == 1 ? "connection" : "connections")" }
    /// `advertisements_count`
    var advertisementsCount: (Int) -> String = { "\($0) \($0 == 1 ? "advertisement" : "advertisements")" }
    /// `status_online`
    var statusOnline = "Online"
    /// `status_warning`
    var statusWarning = "Warning"
    /// `status_offline`
    var statusOffline = "Offline"
    /// `connections_summary`: "{used}/{total} connections active"
    var connectionsSummary: (_ used: Int, _ total: Int) -> String = { "\($0)/\($1) connections active" }
    /// `adapter_info_title`
    var adapterInfoTitle = "Bluetooth adapters"
    /// `my_network`
    var myNetwork = "My network"
    /// `show_map`
    var showMap = "Show map"
    /// `navigation.advertisements`
    var advertisements = "Advertisements"
    /// `navigation.connections`
    var connections = "Connections"
    /// `navigation.visualization`
    var visualization = "Visualization"
    /// `disabled_by_user`
    var disabledByUser = "Disabled by user"
    /// `manage_integration`
    var manageIntegration = "Manage integration"
    /// `option_flow`
    var optionFlow = "Configure Bluetooth options"
    /// `source_option_flow`: "Configure {integration} options"
    var sourceOptionFlow: (String) -> String = { "Configure \($0) options" }
    /// `no_connections`
    var noConnections = "No active connections"
    /// `active_connections`
    var activeConnections = "connections"
    /// `no_advertisements_found`
    var noAdvertisementsFound = "No matching Bluetooth advertisements found"
    /// `no_connection_slot_allocations`
    var noConnectionSlotAllocations = "Can listen for Bluetooth broadcasts but cannot connect to devices"
    /// `no_connection_slots`
    var noConnectionSlots = "No connection slots"
    /// `no_scanner_state_available`
    var noScannerStateAvailable = "No scanner state available"
    /// `scanner_state_unknown`
    var scannerStateUnknown = "State unknown"
    /// `scanning_mode_none`
    var scanningModeNone = "none"
    /// `scanning_mode_active`
    var scanningModeActive = "active"
    /// `scanning_mode_passive`
    var scanningModePassive = "passive"
    /// `scanning_mode_active_label`
    var scanningModeActiveLabel = "Active scanning"
    /// `scanning_mode_passive_label`
    var scanningModePassiveLabel = "Passive scanning"
    /// `scanning_mode_auto_with_current`: "Auto ({current})"
    var scanningModeAutoWithCurrent: (String) -> String = { "Auto (\($0))" }
    /// `scanning_mode_none_label`
    var scanningModeNoneLabel = "No scanning"
    /// `scanner_mode_mismatch`
    var scannerModeMismatch: (_ name: String, _ requested: String, _ current: String) -> String = {
        "\($0) requested \($1) mode but is operating in \($2) mode. The scanner is in a bad state and needs to "
            + "be power cycled."
    }

    /// `scanner_mode_mismatch_remote`
    var scannerModeMismatchRemote = "For proxies: reboot the device"
    /// `scanner_mode_mismatch_usb`
    var scannerModeMismatchUSB = "For USB adapters: unplug and plug back in"
    /// `scanner_mode_mismatch_uart`
    var scannerModeMismatchUART =
        "For UART/onboard adapters: power down the system completely and power it back up"
    /// `address`
    var address = "Address"
    /// `name`
    var name = "Name"
    /// `source`
    var source = "Source"
    /// `rssi`
    var rssi = "RSSI"
    /// `source_address`
    var sourceAddress = "Source address"
    /// `updated`
    var updated = "Updated"
    /// `device`
    var device = "Device"
    /// `device_information`
    var deviceInformation = "Device information"
    /// `open_device`
    var openDevice = "Open device"
    /// `advertisement_data`
    var advertisementData = "Advertisement data"
    /// `manufacturer_data`
    var manufacturerData = "Manufacturer data"
    /// `service_data`
    var serviceData = "Service data"
    /// `service_uuids`
    var serviceUUIDs = "Service UUIDs"
    /// `raw_advertisement`
    var rawAdvertisement = "Raw advertisement"
    /// `copy_to_clipboard` (`ui.panel.config.automation.editor.copy_to_clipboard`)
    var copyToClipboard = "Copy to clipboard"
    /// `area`
    var area = "Area"
    /// `scanners`
    var scanners = "Scanners"
    /// `known_devices`
    var knownDevices = "Known devices"
    /// `unknown_devices`
    var unknownDevices = "Unknown devices"
    /// `ui.common.retry`
    var retry = "Retry"
    /// `ui.common.unknown_error`
    var unknownError = "Unknown error"
    /// `ui.common.enable`
    var enable = "Enable"
    /// `ui.panel.config.integrations.config_entry.enable_restart_confirm`
    var enableRestartConfirm = "Restart Home Assistant to finish enabling this integration"
    /// `ui.panel.config.integrations.config_entry.disable_error`
    var enableError = "Enabling or disabling of the integration failed"
    /// The Home Assistant node of the network's map (`CORE_SOURCE_LABEL`).
    var core = "Home Assistant"

    init() {}
}
