import Foundation
import HADashboardPanelsKit

/// What the preview host answers the Serial panel with: a Zigbee stick in use, a radio an app
/// holds, an adapter Modbus uses, a Z-Wave stick waiting to be set up, a port of an ESPHome
/// device, and a stick that was pulled out.
@MainActor
final class DashboardSerialPreviewServer {
    /// `usb/list_serial_ports`.
    var ports: HADashboardValue = [
        [
            "device": "/dev/serial/by-id/usb-Nabu_Casa_SkyConnect_v1.0_9e2adbd75b8beb11-if00-port0",
            "resolved_device": "/dev/ttyUSB0", "serial_number": "9e2adbd75b8beb11",
            "manufacturer": "Nabu Casa", "description": "SkyConnect v1.0",
            "interface_description": "CP2102N USB to UART Bridge Controller", "interface_num": 0,
            "vid": "10C4", "pid": "EA60", "bcd_device": 256, "matching_integrations": ["zha"],
            "present": true, "discovery_flows": [],
            "consumers": [
                [
                    "kind": "config_entry", "title": "SkyConnect v1.0", "active": true, "domain": "zha",
                    "config_entry_id": "zha",
                ],
                [
                    "kind": "app", "title": "Silicon Labs Multiprotocol", "active": false,
                    "slug": "core_silabs_multiprotocol",
                ],
            ],
        ],
        [
            "device": "/dev/ttyAMA1", "resolved_device": "/dev/ttyAMA1", "serial_number": .null,
            "manufacturer": .null, "description": "Yellow Radio", "vid": .null, "pid": .null,
            "matching_integrations": [], "present": true, "discovery_flows": [],
            "consumers": [[
                "kind": "app", "title": "OpenThread Border Router", "active": true,
                "slug": "core_openthread_border_router",
            ]],
        ],
        [
            "device": "/dev/ttyUSB1", "resolved_device": "/dev/ttyUSB1", "serial_number": "FT4Y1B7K",
            "manufacturer": "FTDI", "description": "FT232R USB UART", "vid": "0403", "pid": "6001",
            "bcd_device": 1536, "matching_integrations": [], "present": true, "consumers": [],
            "discovery_flows": [],
        ],
        [
            "device": "/dev/ttyACM0", "resolved_device": "/dev/ttyACM0", "serial_number": .null,
            "manufacturer": "Silicon Labs", "description": "Z-Stick 7", "vid": "0658", "pid": "0200",
            "bcd_device": 0, "matching_integrations": ["zwave_js"], "present": true, "consumers": [],
            "discovery_flows": [["flow_id": "serial-zwave", "domain": "zwave_js"]],
        ],
        [
            "device": "esphome-hass://01ESP/uart0", "resolved_device": .null, "serial_number": .null,
            "manufacturer": .null, "description": "Utility room proxy", "vid": .null, "pid": .null,
            "matching_integrations": ["zha", "otbr"], "present": true, "consumers": [], "discovery_flows": [],
        ],
        [
            "device": "/dev/serial/by-id/usb-dresden_elektronik_ConBee_II_DE2132111-if00",
            "resolved_device": .null, "serial_number": "DE2132111", "manufacturer": "dresden elektronik",
            "description": "ConBee II", "vid": "1CF1", "pid": "0030", "matching_integrations": ["zha"],
            "present": false, "discovery_flows": [],
            "consumers": [[
                "kind": "config_entry", "title": "Garage Zigbee", "active": false, "domain": "deconz",
                "config_entry_id": "01DECONZ",
            ]],
        ],
    ]

    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: SerialServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .ports: .success(ports)
        }
    }
}
