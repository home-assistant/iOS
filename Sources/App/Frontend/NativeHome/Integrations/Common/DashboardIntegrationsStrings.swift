import Foundation
import HADashboardPanelsKit

/// The words of the connectivity list and the integrations' panels, in English unless the host
/// hands translations in through ``SwiftUICore/EnvironmentValues/dashboardIntegrationsStrings``.
/// Each protocol's words are a struct of its own, under its name.
///
/// The English is the frontend's (`src/translations/en.json`), key by key.
/// Held by reference, as the pages' other words are: a view that reads them from the environment
/// then carries a pointer rather than every word, which on a phone's main thread is the difference
/// between a form that opens and a stack that overflows.
final class DashboardIntegrationsStrings {
    // MARK: The connectivity list (`ha-config-connectivity`)

    /// `ui.panel.config.dashboard.connectivity.main`
    var connectivityTitle = "Connectivity"
    /// `ui.panel.config.dashboard.connectivity.secondary`
    var connectivityDescription = "Communication protocols and radios for your devices"
    /// `ui.panel.config.dashboard.<page>.main`
    var pageTitle: (ConnectivityPage) -> String = { page in
        switch page {
        case .matter: "Matter"
        case .zha: "Zigbee"
        case .zwaveJS: "Z-Wave"
        case .knx: "KNX"
        case .lorawan: "LoRaWAN"
        case .mqtt: "MQTT"
        case .thread: "Thread"
        case .bluetooth: "Bluetooth"
        case .serial: "Serial"
        case .modbus: "Modbus"
        case .infrared: "Infrared"
        case .radioFrequency: "Radio frequency"
        case .insteon: "Insteon"
        case .tags: "Tags"
        }
    }

    /// `ui.panel.config.dashboard.<page>.secondary`
    var pageDescription: (ConnectivityPage) -> String = { page in
        switch page {
        case .matter: "Cross-vendor smart home standard"
        case .zha: "Low-power mesh network"
        case .zwaveJS: "Sub-GHz mesh protocol"
        case .knx: "Building automation standard"
        case .lorawan: "Long-range wireless devices and connections"
        case .mqtt: "Lightweight network protocol designed for IoT devices"
        case .thread: "Mesh network for Matter, ESPHome, and other IoT devices"
        case .bluetooth: "Local adapters or network proxies for BLE devices"
        case .serial: "Serial ports and the integrations and apps using them"
        case .modbus: "Industrial devices sharing a serial or network link"
        case .infrared: "Control anything with a remote."
        case .radioFrequency: "Control radio-based devices."
        case .insteon: "Dual-mesh home automation"
        case .tags: "Set up NFC tags and QR codes"
        }
    }

    // MARK: Shared by the panels

    /// What a page says when what it reads could not be read and the server gave no reason.
    var failedToLoad = "Failed to load"
    /// `ui.common.yes`
    var yes = "Yes"
    /// `ui.common.no`
    var no = "No"
    /// `ui.common.save`
    var save = "Save"
    /// `ui.common.delete`
    var delete = "Delete"
    /// `ui.common.remove`
    var remove = "Remove"
    /// `ui.common.refresh`
    var refresh = "Refresh"
    /// `ui.common.continue`
    var continueLabel = "Continue"
    /// `ui.common.back`
    var back = "Back"
    /// `ui.common.next`
    var next = "Next"
    /// `ui.common.done`
    var done = "Done"
    /// `ui.common.copy`
    var copy = "Copy"
    /// `ui.common.unknown`
    var unknown = "Unknown"
    /// `ui.common.search`
    var search = "Search"
    /// `ui.common.name`
    var name = "Name"
    /// `ui.common.menu`
    var menu = "Menu"
    /// `ui.common.submit`
    var submit = "Submit"
    /// `ui.common.and`
    var and = "and"

    // MARK: An integration's page and a device's page (`ha-config-integration-page`, `integration-elements`)

    /// `ui.panel.config.integrations.integration_page.open_config_panel`
    var integrationPageOpenConfigPanel: (String) -> String = { name in
        "\(name) settings"
    }

    /// `ui.panel.config.integrations.integration_page.add_device`
    var integrationPageAddDevice = "Add device"
    /// `ui.panel.config.integrations.config_flow.missing_zwave_zigbee_title`
    var configFlowMissingTitle: (String) -> String = { integration in
        "\(integration) is not set up"
    }

    /// `ui.panel.config.integrations.config_flow.missing_zwave_zigbee`: the brand, the words of
    /// the link to the supported hardware, the integration.
    var configFlowMissingZwaveZigbee: (String, String, String) -> String = { brand, hardware, integration in
        "To add a \(brand) device, you first need \(hardware) and the \(integration) integration set up. "
            + "If you already have the hardware then you can proceed with the setup of \(integration)."
    }

    /// `ui.panel.config.integrations.config_flow.missing_matter`: the brand, the integration, the
    /// words of the link to the supported hardware.
    var configFlowMissingMatter: (String, String, String) -> String = { brand, integration, hardware in
        "To add a \(brand) device, you first need the \(integration) integration and \(hardware). "
            + "Do you want to proceed with the setup of \(integration)?"
    }

    /// `ui.panel.config.integrations.config_flow.supported_hardware`
    var configFlowSupportedHardware = "supported hardware"
    /// `ui.panel.config.integrations.config_flow.proceed`
    var configFlowProceed = "Proceed"

    // MARK: The protocols

    var zha = DashboardZHAStrings()
    var zwaveJS = DashboardZWaveJSStrings()
    var matter = DashboardMatterStrings()
    var thread = DashboardThreadStrings()
    var bluetooth = DashboardBluetoothStrings()
    var mqtt = DashboardMQTTStrings()
    var lorawan = DashboardLoRaWANStrings()
    var infrared = DashboardInfraredStrings()
    var radioFrequency = DashboardRadioFrequencyStrings()
    var serial = DashboardSerialStrings()
    var modbus = DashboardModbusStrings()

    init() {}
}
