import Foundation
import HADashboardPanelsKit

/// The words of the Modbus panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
struct DashboardModbusStrings {
    // MARK: `ui.panel.config.modbus`

    /// `ui.panel.config.modbus.title`
    var title = "Modbus"
    /// `ui.panel.config.modbus.status_summary`
    var statusSummary: (Int, Int) -> String = { units, total in
        "\(units == 1 ? "\(units) unit" : "\(units) units") on \(total == 1 ? "\(total) connection" : "\(total) connections")"
    }

    /// `ui.panel.config.modbus.connections`
    var connections = "Connections"
    /// `ui.panel.config.modbus.connections_description`
    var connectionsDescription =
        "Every integration talking to a Modbus device shares one connection to it. A hub configured "
            + "in YAML keeps a connection of its own."
    /// `ui.panel.config.modbus.configured_in_yaml`
    var configuredInYaml = "Configured in YAML"
    /// `ui.panel.config.modbus.state_connected`
    var stateConnected = "Connected"
    /// `ui.panel.config.modbus.state_not_connected`
    var stateNotConnected = "Not connected"
    /// `ui.panel.config.modbus.state_open`
    var stateOpen = "Open"
    /// `ui.panel.config.modbus.state_closed`
    var stateClosed = "Closed"
    /// `ui.panel.config.modbus.no_connections`
    var noConnections = "No Modbus connections"
    /// `ui.panel.config.modbus.no_connections_description`
    var noConnectionsDescription =
        "A connection opens as soon as an integration starts talking to a Modbus device."
    /// `ui.panel.config.modbus.loading_error`
    var loadingError = "Failed to load Modbus connections"
    /// `ui.panel.config.modbus.units`: "{count, plural,\n one {Unit {ids}}\n other {Units {ids}}\n}"
    var units: (Int, String) -> String = { count, ids in
        "\(count == 1 ? "Unit \(ids)" : "Units \(ids)")"
    }

    /// `ui.panel.config.modbus.view_serial_port`
    var viewSerialPort = "View this port under Serial"
    /// `ui.panel.config.modbus.transport.tcp`
    var transportTcp = "TCP"
    /// `ui.panel.config.modbus.transport.udp`
    var transportUdp = "UDP"
    /// `ui.panel.config.modbus.transport.serial`
    var transportSerial = "Serial"
    init() {}
}
