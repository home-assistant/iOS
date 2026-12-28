import Foundation
import HADashboardPanelsKit

/// The Zigbee network of the preview server, shaped as the frontend's types (`src/data/zha.ts`).
/// Times are counted back from the fixtures' noon (``DashboardSystemPreviewServer/now``).
@MainActor
enum DashboardZHAPreviewFixtures {
    static let coordinatorIEEE = "00:12:4b:00:25:8c:1a:01"
    static let plugIEEE = "00:0d:6f:00:0a:90:69:e7"
    static let bulbIEEE = "ec:1b:bd:ff:fe:3a:77:10"
    static let motionIEEE = "00:15:8d:00:04:5b:22:9c"
    static let doorIEEE = "00:15:8d:00:06:7e:41:d3"
    static let buttonIEEE = "00:17:88:01:0b:c4:55:f2"

    private static func lastSeen(_ secondsAgo: TimeInterval) -> HADashboardValue {
        let formatter = ISO8601DateFormatter()
        return .string(formatter.string(from: DashboardSystemPreviewServer.now.addingTimeInterval(-secondsAgo)))
    }

    private static func neighbor(_ ieee: String, lqi: Int, relationship: String) -> HADashboardValue {
        [
            "ieee": .string(ieee), "nwk": "0x1a2b", "lqi": .string(String(lqi)), "depth": "1",
            "relationship": .string(relationship),
        ]
    }

    private static func device(
        _ ieee: String,
        name: String,
        given: String? = nil,
        nwk: Int,
        type: String,
        power: String,
        manufacturer: String,
        model: String,
        lqi: Int?,
        available: Bool = true,
        seen: TimeInterval = 120,
        entities: [HADashboardValue],
        registryId: String,
        neighbors: [HADashboardValue] = []
    ) -> HADashboardValue {
        var device: [String: HADashboardValue] = [
            "ieee": .string(ieee), "nwk": .number(Double(nwk)), "name": .string(name),
            "available": .bool(available), "last_seen": lastSeen(seen), "manufacturer": .string(manufacturer),
            "model": .string(model), "quirk_applied": .bool(manufacturer == "IKEA of Sweden"),
            "quirk_class": "zigpy.device.Device", "entities": .array(entities), "manufacturer_code": 4476,
            "device_reg_id": .string(registryId), "power_source": .string(power), "device_type": .string(type),
            "active_coordinator": .bool(type == "Coordinator"), "neighbors": .array(neighbors), "routes": [],
            "signature": [
                "node_descriptor": ["logical_type": 1, "manufacturer_code": 4476, "mac_capability_flags": 142],
                "endpoints": ["1": [
                    "profile_id": "0x0104", "device_type": "0x0100", "input_clusters": ["0x0000", "0x0006"],
                    "output_clusters": ["0x0019"],
                ]],
                "manufacturer": .string(manufacturer), "model": .string(model),
            ],
        ]
        if let given {
            device["user_given_name"] = .string(given)
        }
        if let lqi {
            device["lqi"] = .number(Double(lqi))
            device["rssi"] = .number(Double(-90 + lqi / 4))
        }
        return .object(device)
    }

    /// `zha/devices`.
    static let devices: [HADashboardValue] = [
        device(
            coordinatorIEEE, name: "Silicon Labs EZSP", given: "Connect ZBT-1", nwk: 0, type: "Coordinator",
            power: "Mains", manufacturer: "Silicon Labs", model: "EZSP", lqi: 255, entities: [],
            registryId: "zha-coordinator",
            neighbors: [
                neighbor(plugIEEE, lqi: 212, relationship: "Child"),
                neighbor(bulbIEEE, lqi: 164, relationship: "Child"),
                neighbor(motionIEEE, lqi: 96, relationship: "Child"),
            ]
        ),
        device(
            plugIEEE, name: "IKEA of Sweden TRADFRI control outlet", given: "Coffee machine plug", nwk: 6699,
            type: "Router", power: "Mains", manufacturer: "IKEA of Sweden", model: "TRADFRI control outlet",
            lqi: 212,
            entities: [["entity_id": "switch.coffee_machine_plug", "name": "", "original_name": "Switch"]],
            registryId: "zha-plug",
            neighbors: [
                neighbor(coordinatorIEEE, lqi: 220, relationship: "Parent"),
                neighbor(doorIEEE, lqi: 22, relationship: "Child"),
            ]
        ),
        device(
            bulbIEEE, name: "IKEA of Sweden TRADFRI bulb E27 WS", given: "Desk lamp", nwk: 44201, type: "Router",
            power: "Mains", manufacturer: "IKEA of Sweden", model: "TRADFRI bulb E27 WS", lqi: 164,
            entities: [["entity_id": "light.desk_lamp", "name": "", "original_name": "Light"]],
            registryId: "zha-bulb",
            neighbors: [neighbor(coordinatorIEEE, lqi: 170, relationship: "Parent")]
        ),
        device(
            motionIEEE, name: "LUMI lumi.sensor_motion.aq2", given: "Hallway motion", nwk: 15020, type: "EndDevice",
            power: "Battery or Unknown", manufacturer: "LUMI", model: "lumi.sensor_motion.aq2", lqi: 96,
            entities: [
                ["entity_id": "binary_sensor.hallway_motion", "name": "Motion", "original_name": "Motion"],
                ["entity_id": "sensor.hallway_motion_battery", "name": "Battery", "original_name": "Battery"],
            ],
            registryId: "zha-motion"
        ),
        device(
            doorIEEE, name: "LUMI lumi.sensor_magnet.aq2", given: "Front door", nwk: 51234, type: "EndDevice",
            power: "Battery or Unknown", manufacturer: "LUMI", model: "lumi.sensor_magnet.aq2", lqi: 28,
            entities: [["entity_id": "binary_sensor.front_door", "name": "Opening", "original_name": "Opening"]],
            registryId: "zha-door"
        ),
        device(
            buttonIEEE, name: "Philips RWL021", nwk: 8713, type: "EndDevice", power: "Battery or Unknown",
            manufacturer: "Philips", model: "RWL021", lqi: 140, available: false, seen: 3 * 24 * 3600,
            entities: [], registryId: "zha-button"
        ),
    ]

    /// `zha/devices/groupable`: the first endpoint of every device that has entities.
    static func endpoints(of devices: [HADashboardValue]) -> [HADashboardValue] {
        devices.filter { $0["entities"]?.arrayValue?.isEmpty == false }.map { device in
            ["device": device, "endpoint_id": 1, "entities": device["entities"] ?? []]
        }
    }

    /// `zha/groups`.
    static let groups: [HADashboardValue] = [
        [
            "name": "Office lights", "group_id": 2,
            "members": .array(endpoints(of: devices.filter { $0["ieee"]?.stringValue == bulbIEEE })),
        ],
        ["name": "All plugs", "group_id": 5, "members": []],
    ]

    /// `zha/devices/clusters`.
    static let clusters: HADashboardValue = [
        ["name": "OnOff", "id": 6, "endpoint_id": 1, "type": "in"],
        ["name": "Basic", "id": 0, "endpoint_id": 1, "type": "in"],
        ["name": "LevelControl", "id": 8, "endpoint_id": 1, "type": "in"],
        ["name": "Ota", "id": 25, "endpoint_id": 1, "type": "out"],
    ]

    /// `zha/devices/clusters/attributes`.
    static let attributes: HADashboardValue = [
        ["name": "on_off", "id": 0], ["name": "start_up_on_off", "id": 16387], ["name": "on_time", "id": 16385],
    ]

    /// `zha/devices/clusters/commands`.
    static let commands: HADashboardValue = [
        ["name": "on", "id": 1, "type": "server", "schema": []],
        ["name": "off", "id": 0, "type": "server", "schema": []],
        ["name": "toggle", "id": 2, "type": "server", "schema": []],
        [
            "name": "on_with_timed_off", "id": 66, "type": "server",
            "schema": [
                ["type": "integer", "name": "on_off_control", "required": true],
                ["type": "integer", "name": "on_time", "required": true],
                ["type": "integer", "name": "off_wait_time", "required": true],
            ],
        ],
    ]

    /// `zha/configuration`.
    static let configuration: HADashboardValue = [
        "data": [
            "zha_options": [
                "enable_identify_on_join": true, "default_light_transition": 0.5, "enhanced_light_transition": false,
                "light_transitioning_flag": true, "group_members_assume_state": true,
                "consider_unavailable_mains": 7200, "consider_unavailable_battery": 21600,
                "enable_mains_startup_polling": true,
            ],
            "zha_alarm_options": ["alarm_master_code": "1234", "alarm_failed_tries": 3,
                                  "alarm_arm_requires_code": false],
        ],
        "schemas": [
            "zha_options": [["type": "boolean", "name": "enable_identify_on_join", "default": true]],
            "zha_alarm_options": [
                ["type": "string", "name": "alarm_master_code", "required": true],
                ["type": "integer", "name": "alarm_failed_tries", "required": true],
                ["type": "boolean", "name": "alarm_arm_requires_code", "required": true],
            ],
        ],
    ]

    /// A `ZHANetworkBackup`.
    static func backup(channel: Int) -> HADashboardValue {
        [
            "backup_time": "2026-12-01T12:00:00+00:00",
            "network_info": [
                "extended_pan_id": "dd:dd:dd:dd:dd:dd:dd:dd", "pan_id": "1A2B", "nwk_update_id": 0,
                "nwk_manager_id": "0000", "channel": .number(Double(channel)),
                "channel_mask": [.number(Double(channel))],
                "security_level": 5, "children": [], "nwk_addresses": [:], "stack_specific": [:], "metadata": [:],
                "key_table": [],
            ],
            "node_info": ["nwk": "0000", "ieee": .string(coordinatorIEEE), "logical_type": "coordinator"],
        ]
    }

    /// `zha/network/settings`.
    static func networkSettings(channel: Int, path: String) -> HADashboardValue {
        [
            "settings": backup(channel: channel),
            "radio_type": "ezsp",
            "device": ["path": .string(path), "baudrate": 115_200, "flow_control": "hardware"],
        ]
    }

    /// A device that joins while the network is open: found, then interviewed.
    static let permitMessages: [HADashboardValue] = {
        var joining = device(
            "a4:c1:38:0e:55:21:9b:07", name: "_TZ3000_xr3htd96 TS0201", nwk: 30111, type: "EndDevice",
            power: "Battery or Unknown", manufacturer: "_TZ3000_xr3htd96", model: "TS0201", lqi: 180,
            entities: [], registryId: "zha-joining"
        ).objectValue ?? [:]
        joining["pairing_status"] = "PAIRED"
        var interviewed = joining
        interviewed["pairing_status"] = "INTERVIEW_COMPLETE"
        return [
            ["type": "log_output", "log_entry": ["message": "[0x759f] Device joined a4:c1:38:0e:55:21:9b:07"]],
            ["type": "device_joined", "device_info": .object(joining)],
            ["type": "log_output", "log_entry": ["message": "[0x759f] Discovered basic device information"]],
            ["type": "raw_device_initialized", "device_info": .object(interviewed)],
        ]
    }()

    /// A reconfiguration that binds and configures two clusters, then is done.
    static let reconfigureMessages: [HADashboardValue] = [
        [
            "type": "zha_channel_bind",
            "zha_channel_msg_data": ["cluster_name": "OnOff", "cluster_id": 6, "success": true],
        ],
        [
            "type": "zha_channel_configure_reporting",
            "zha_channel_msg_data": ["cluster_name": "OnOff", "cluster_id": 6, "attributes": [
                ["id": 0, "name": "on_off", "status": "SUCCESS", "min": 0, "max": 900, "change": 1],
            ]],
        ],
        [
            "type": "zha_channel_bind",
            "zha_channel_msg_data": ["cluster_name": "LevelControl", "cluster_id": 8, "success": true],
        ],
        ["type": "zha_channel_cfg_done"],
    ]
}
