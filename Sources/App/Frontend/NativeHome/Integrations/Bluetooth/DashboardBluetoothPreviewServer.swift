import Foundation
import HADashboardPanelsKit

/// What the preview host answers the Bluetooth panel with: an adapter of the server, an ESPHome
/// proxy in the kitchen, a disabled adapter, and a handful of advertisements, for previews, tests
/// and the demo. Times are counted back from ``DashboardSystemPreviewServer/now``.
@MainActor
final class DashboardBluetoothPreviewServer {
    /// Whether the proxy scans in another mode than it was asked to, which draws the warning.
    var hasModeMismatch = false
    /// Whether the server has any adapter at all; `false` draws the empty pages.
    var hasAdapters = true
    /// The entries enabled from the pages, kept so the demo shows them enabled.
    private(set) var enabledEntries: Set<String> = []

    static let adapterAddress = "00:1A:7D:DA:71:13"
    static let proxyAddress = "AA:BB:CC:11:22:33"

    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: BluetoothServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .devices:
            return .success(hasAdapters ? Self.devices : [])
        case let .configEntries(domain):
            let entries = hasAdapters ? configEntries : []
            return .success(.array(entries.filter { domain == nil || $0["domain"]?.stringValue == domain }))
        case let .enableConfigEntry(entryId):
            enabledEntries.insert(entryId)
            return .success(["require_restart": false])
        }
    }

    /// What the server sends to a subscription, then nothing more.
    func events(_ subscription: BluetoothServerSubscription) -> AsyncStream<HADashboardValue> {
        let messages: [HADashboardValue]
        if !hasAdapters {
            messages = []
        } else {
            switch subscription {
            case .advertisements: messages = [["add": Self.advertisements]]
            case .scannerDetails: messages = [["add": Self.scanners]]
            case .connectionAllocations: messages = [Self.allocations]
            case .scannerState: messages = scannerStates
            }
        }
        return AsyncStream { continuation in
            for message in messages {
                continuation.yield(message)
            }
            continuation.finish()
        }
    }

    /// Every config entry of the server: the Bluetooth ones, and the ESPHome one behind the proxy.
    var configEntries: [HADashboardValue] {
        [
            entry("01BT", domain: "bluetooth", title: "hci0 (\(Self.adapterAddress))"),
            entry("01BTPROXY", domain: "bluetooth", title: "kitchen-proxy (\(Self.proxyAddress))"),
            entry("01BTOLD", domain: "bluetooth", title: "hci1 (00:1A:7D:DA:71:99)", isDisabled: true),
            entry("01BTGONE", domain: "bluetooth", title: "hallway-proxy (AA:BB:CC:44:55:66)", isDisabled: true),
            entry("esphome", domain: "esphome", title: "Kitchen proxy"),
        ]
    }

    private func entry(_ id: String, domain: String, title: String, isDisabled: Bool = false) -> HADashboardValue {
        [
            "entry_id": .string(id), "domain": .string(domain), "title": .string(title), "source": "user",
            "state": isDisabled && !enabledEntries.contains(id) ? "not_loaded" : "loaded",
            "supports_options": true,
            "disabled_by": isDisabled && !enabledEntries.contains(id) ? "user" : .null,
        ]
    }

    static let devices: HADashboardValue = [
        [
            "id": "bt_hci0", "name": "hci0 (\(adapterAddress))", "name_by_user": "Home Assistant Yellow",
            "area_id": "attic", "config_entries": ["01BT"], "primary_config_entry": "01BT",
            "connections": [["bluetooth", .string(adapterAddress)]],
        ],
        [
            "id": "bt_proxy", "name": "kitchen-proxy (\(proxyAddress))", "area_id": "kitchen",
            "config_entries": ["01BTPROXY"], "primary_config_entry": "01BTPROXY", "via_device_id": "esphome_proxy",
            "connections": [["bluetooth", .string(proxyAddress)]],
        ],
        [
            "id": "esphome_proxy", "name": "Kitchen proxy", "manufacturer": "Espressif", "model": "ESP32-C3",
            "area_id": "kitchen", "config_entries": ["esphome"], "primary_config_entry": "esphome",
            "connections": [["mac", "aa:bb:cc:11:22:30"]],
        ],
        [
            "id": "bt_hci1", "name": "hci1 (00:1A:7D:DA:71:99)", "config_entries": ["01BTOLD"],
            "primary_config_entry": "01BTOLD", "connections": [["bluetooth", "00:1A:7D:DA:71:99"]],
        ],
        [
            "id": "thermometer", "name": "LYWSD03MMC", "name_by_user": "Bedroom thermometer",
            "manufacturer": "Xiaomi", "model": "LYWSD03MMC", "area_id": "bedroom", "config_entries": ["xiaomi_ble"],
            "connections": [["bluetooth", "A4:C1:38:5B:0F:21"]],
        ],
    ]

    static let scanners: HADashboardValue = [
        [
            "source": .string(adapterAddress), "connectable": true, "name": "hci0 (\(adapterAddress))",
            "adapter": "hci0", "scanner_type": "usb",
        ],
        [
            "source": .string(proxyAddress), "connectable": true, "name": "kitchen-proxy (\(proxyAddress))",
            "adapter": "kitchen-proxy", "scanner_type": "remote",
        ],
    ]

    static let allocations: HADashboardValue = [
        [
            "source": .string(adapterAddress), "slots": 5, "free": 3,
            "allocated": ["A4:C1:38:5B:0F:21", "C8:47:8C:12:34:56"],
        ],
        ["source": .string(proxyAddress), "slots": 3, "free": 3, "allocated": []],
    ]

    private var scannerStates: [HADashboardValue] {
        [
            [
                "source": .string(Self.adapterAddress), "adapter": "hci0", "current_mode": "active",
                "requested_mode": "active",
            ],
            [
                "source": .string(Self.proxyAddress), "adapter": "kitchen-proxy",
                "current_mode": hasModeMismatch ? "passive" : "active", "requested_mode": "active",
            ],
        ]
    }

    private static func time(_ secondsAgo: TimeInterval) -> HADashboardValue {
        .number(DashboardSystemPreviewServer.now.addingTimeInterval(-secondsAgo).timeIntervalSince1970)
    }

    static let advertisements: HADashboardValue = [
        [
            "address": "A4:C1:38:5B:0F:21", "connectable": true, "manufacturer_data": [:],
            "name": "LYWSD03MMC", "rssi": -62, "service_data": [
                "0000fe95-0000-1000-8000-00805f9b34fb": "30585b05a5210f5b38c1a428010000",
            ],
            "service_uuids": ["0000fe95-0000-1000-8000-00805f9b34fb"], "source": .string(adapterAddress),
            "time": time(4), "tx_power": .null,
            "raw": "020106151695fe30585b05a5210f5b38c1a428010000",
        ],
        [
            "address": "C8:47:8C:12:34:56", "connectable": true, "manufacturer_data": ["76": "0215fda50693a4e24fb1"],
            "name": "Desk lamp", "rssi": -48, "service_data": [:], "service_uuids": [],
            "source": .string(adapterAddress), "time": time(12), "tx_power": -4, "raw": .null,
        ],
        [
            "address": "F1:9D:2B:77:01:AC", "connectable": false, "manufacturer_data": ["6": "0109202200aa"],
            "name": "F1:9D:2B:77:01:AC", "rssi": -81, "service_data": [:], "service_uuids": [],
            "source": .string(proxyAddress), "time": time(31), "tx_power": .null, "raw": .null,
        ],
        [
            "address": "D0:03:4B:E2:9C:10", "connectable": true, "manufacturer_data": [:],
            "name": "Plant sensor", "rssi": -74, "service_data": [
                "0000fcd2-0000-1000-8000-00805f9b34fb": "4002c40903bf13",
            ],
            "service_uuids": ["0000fcd2-0000-1000-8000-00805f9b34fb"], "source": .string(proxyAddress),
            "time": time(95), "tx_power": .null, "raw": .null,
        ],
    ]
}
