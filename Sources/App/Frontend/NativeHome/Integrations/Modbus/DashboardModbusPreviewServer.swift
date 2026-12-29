import Foundation
import HADashboardPanelsKit

/// What the preview host answers the Modbus panel with: a network connection two integrations
/// share, and a serial one of a hub written in YAML.
@MainActor
final class DashboardModbusPreviewServer {
    /// `modbus/connections/list`.
    var connections: HADashboardValue = [
        "connections": [
            [
                "endpoint": ["tcp", "192.0.2.40", 502], "connected": true, "source": "config_entry",
                "units": ["01SOLAR": [1, 2], "01METER": [10]],
            ],
            [
                "endpoint": ["serial", "/dev/ttyUSB1"], "connected": false, "source": "yaml",
                "units": ["heat_pump": [1]],
            ],
        ],
    ]

    /// `config_entries/get`: the integrations that hold the network connection.
    var configEntries: HADashboardValue = [
        [
            "entry_id": "01SOLAR",
            "domain": "solaredge_modbus",
            "title": "SolarEdge inverter",
            "source": "user",
            "state": "loaded",
        ],
        ["entry_id": "01METER", "domain": "modbus_meter", "title": "Energy meter", "source": "user", "state": "loaded"],
    ]

    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: ModbusServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .connections: .success(connections)
        case .configEntries: .success(configEntries)
        }
    }
}
