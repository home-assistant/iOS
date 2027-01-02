import Foundation
import HADashboardPanelsKit

/// What the preview host answers the LoRaWAN panel with: a ChirpStack server with two gateways and
/// a The Things Network application, and the farm's sensors on them, for previews, tests and the
/// demo. Times are counted back from ``DashboardSystemPreviewServer/now``.
@MainActor
final class DashboardLoRaWANPreviewServer {
    /// What `lorawan/subscribe_devices` sends.
    var network: HADashboardValue = DashboardLoRaWANPreviewServer.network

    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: LoRaWANServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .registryDevices: .success(Self.registryDevices)
        case .configEntries: .success(Self.configEntries)
        }
    }

    /// What the server sends to a subscription, which then stays open.
    func events(_ subscription: LoRaWANServerSubscription) -> AsyncStream<HADashboardValue> {
        let network = network
        return AsyncStream { continuation in
            switch subscription {
            case .devices: continuation.yield(network)
            }
        }
    }

    private static let chirpStack: HADashboardValue = [
        "entry_id": "01CHIRP", "domain": "chirpstack", "title": "Farm ChirpStack",
        "configuration_url": "https://chirpstack.example.com",
    ]

    private static let things: HADashboardValue = .object([
        "entry_id": "01TTN", "domain": "thethingsnetwork", "title": "The Things Network",
        "configuration_url": .null,
    ])

    static let network: HADashboardValue = [
        "connections": [chirpStack, things],
        "devices": [
            device("a84041b2c1800001", "Water trough", "Dragino", "LDS03A", id: "lora-1", [
                "application_id": "farm", "last_uplink": ago(minutes: 4), "last_join": ago(minutes: 60 * 24 * 12),
                "last_status": ago(minutes: 55), "battery_level": 87.4, "downlink_margin": 14,
                "receptions": [
                    ["gateway_id": "0016c001f1500001", "rssi": -97, "snr": 7.5],
                    ["gateway_id": "0016c001f1500002", "rssi": -113, "snr": -4.2],
                ],
            ]),
            device("24e124136b500002", "Barn climate", "Milesight", "EM300-TH", id: "lora-2", [
                "application_id": "farm", "last_uplink": ago(minutes: 11), "last_join": ago(minutes: 60 * 24 * 40),
                "last_status": ago(minutes: 200), "external_power_source": true,
                "receptions": [["gateway_id": "0016c001f1500001", "rssi": -71, "snr": 10]],
            ]),
            device("70b3d57ed0060003", "Field gate", "Dragino", "LDS02", support: "integration_not_configured", [
                "application_id": "farm", "last_uplink": ago(minutes: 95), "last_join": ago(minutes: 60 * 24 * 3),
                "battery_level": 42, "downlink_margin": 6,
                "receptions": [.object(["gateway_id": "0016c001f1500002", "rssi": -108, "snr": .null])],
            ]),
            device("70b3d57ed0060004", "", nil, nil, support: "missing_identity", [
                "last_join": ago(minutes: 60 * 5), "receptions": [],
            ]),
            device("0004a30b00f20005", "Beehive scale", "Elsys", "ERS Lite", connection: things, id: "lora-5", [
                "application_id": "hives", "last_uplink": ago(minutes: 32), "last_status": ago(minutes: 500),
                "battery_level": 63, "receptions": [["gateway_id": "eui-b827ebfffe000009", "rssi": -89, "snr": 6.8]],
            ]),
        ],
    ]

    private static let registryDevices: HADashboardValue = [
        ["id": "lora-1", "name": "Water trough", "config_entries": ["01DRAGINO"], "primary_config_entry": "01DRAGINO"],
        ["id": "lora-2", "name": "Barn climate", "config_entries": ["01MILE"], "primary_config_entry": "01MILE"],
        ["id": "lora-5", "name": "Beehive scale", "config_entries": ["01ELSYS"], "primary_config_entry": "01ELSYS"],
    ]

    private static let configEntries: HADashboardValue = [
        ["entry_id": "01DRAGINO", "domain": "dragino", "title": "Dragino", "source": "user", "state": "loaded"],
        ["entry_id": "01MILE", "domain": "milesight", "title": "Milesight", "source": "user", "state": "loaded"],
        ["entry_id": "01ELSYS", "domain": "elsys", "title": "Elsys", "source": "user", "state": "loaded"],
    ]

    private static func ago(minutes: Double) -> HADashboardValue {
        let date = DashboardSystemPreviewServer.now.addingTimeInterval(-60 * minutes)
        return .string(ISO8601DateFormatter().string(from: date))
    }

    private static func device(
        _ devEUI: String,
        _ name: String,
        _ manufacturer: String?,
        _ model: String?,
        connection: HADashboardValue = chirpStack,
        support: String = "supported",
        id: String? = nil,
        _ details: [String: HADashboardValue]
    ) -> HADashboardValue {
        var device: [String: HADashboardValue] = [
            "dev_eui": .string(devEUI), "name": .string(name),
            "manufacturer": manufacturer.map { .string($0) } ?? .null,
            "model": model.map { .string($0) } ?? .null,
            "device_id": id.map { .string($0) } ?? .null,
            "connection": connection, "support": .string(support), "application_id": .null,
            "last_uplink": .null, "last_join": .null, "last_status": .null, "battery_level": .null,
            "external_power_source": false, "downlink_margin": .null,
        ]
        device.merge(details) { _, detail in detail }
        return .object(device)
    }
}
