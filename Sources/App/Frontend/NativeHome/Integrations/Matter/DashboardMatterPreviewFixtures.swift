import Foundation
import HADashboardPanelsKit

/// The Matter network of the preview server, shaped as the frontend's types
/// (`src/data/matter.ts`).
@MainActor
enum DashboardMatterPreviewFixtures {
    /// `matter/network_topology`: a border router, a Wi-Fi access point, and four nodes of which
    /// one does not answer.
    static let topology: HADashboardValue = [
        "collected_at": 1_797_940_800,
        "nodes": [
            [
                "id": "br-1", "kind": "border_router", "network_type": "thread", "host_name": "HomePod-Living-Room",
                "vendor_name": "Apple", "model_name": "HomePod mini", "network_name": "MyHome",
            ],
            ["id": "ap-1", "kind": "wifi_ap", "network_type": "wifi", "ssid": "Home Wi-Fi"],
            [
                "id": "node-1", "kind": "node", "network_type": "thread", "node_id": 12, "ha_device_id": "matter-1",
                "role": "router", "available": true, "network_name": "MyHome",
            ],
            [
                "id": "node-2", "kind": "node", "network_type": "thread", "node_id": 14, "ha_device_id": "matter-2",
                "role": "sleepy_end_device", "available": true, "network_name": "MyHome",
            ],
            [
                "id": "node-3", "kind": "node", "network_type": "wifi", "node_id": 18, "ha_device_id": "matter-3",
                "available": false, "network_name": "Home Wi-Fi",
            ],
            [
                "id": "node-4", "kind": "node", "network_type": "ethernet", "node_id": 21, "ha_device_id": "matter-4",
                "is_bridge": true, "available": true,
            ],
        ],
        "connections": [],
    ]

    /// `matter/node_diagnostics`.
    static let diagnostics: HADashboardValue = [
        "node_id": 12, "network_type": "thread", "node_type": "routing_end_device", "network_name": "MyHome",
        "ip_adresses": ["fd12:3456:789a:1::c8", "fe80::1c2b:3aff:fe4d:5e6f"], "mac_address": "1e:2b:3a:4d:5e:6f",
        "available": true, "active_fabric_index": 1,
        "active_fabrics": [
            [
                "fabric_id": 1,
                "vendor_id": 4939,
                "fabric_index": 1,
                "fabric_label": "Home Assistant",
                "vendor_name": "Nabu Casa",
            ],
            ["fabric_id": 2, "vendor_id": 4937, "fabric_index": 2, "fabric_label": "", "vendor_name": "Apple Home"],
            ["fabric_id": 3, "vendor_id": 24582, "fabric_index": 3, "fabric_label": "Google", "vendor_name": .null],
        ],
    ]

    /// The action `matter.get_lock_info`'s answer for a lock (`MatterLockInfo`).
    static let lockInfo: HADashboardValue = [
        "supports_user_management": true, "supported_credential_types": ["pin", "rfid"], "max_users": 10,
        "max_pin_users": 10, "max_rfid_users": 10, "max_credentials_per_user": 5, "min_pin_length": 4,
        "max_pin_length": 8, "min_rfid_length": 4, "max_rfid_length": 20,
    ]

    /// The users of the action `matter.get_lock_users`'s answer (`MatterLockUser`): two in use, and
    /// a slot that is free.
    static let lockUsers: [HADashboardValue] = [
        [
            "user_index": 1, "user_name": "Bruno", "user_unique_id": 1, "user_status": "occupied_enabled",
            "user_type": "unrestricted_user", "credential_rule": "single",
            "credentials": [["type": "pin", "index": 1], ["type": "rfid", "index": 1]], "next_user_index": 2,
        ],
        [
            "user_index": 2, "user_name": .null, "user_unique_id": 2, "user_status": "occupied_enabled",
            "user_type": "disposable_user", "credential_rule": "single", "credentials": [["type": "pin", "index": 2]],
            "next_user_index": .null,
        ],
        [
            "user_index": 3, "user_name": .null, "user_unique_id": .null, "user_status": "available",
            "user_type": "unrestricted_user", "credential_rule": "single", "credentials": [], "next_user_index": .null,
        ],
    ]

    /// `matter/ping_node`: which of the node's addresses answered.
    static let ping: HADashboardValue = ["fd12:3456:789a:1::c8": true, "fe80::1c2b:3aff:fe4d:5e6f": false]

    /// `matter/open_commissioning_window`.
    static let commissioning: HADashboardValue = [
        "setup_pin_code": 20_202_021, "setup_manual_code": "34970112332", "setup_qr_code": "MT:Y.K9042C00KA0648G00",
        "discriminator": 3840, "vendor_id": 4939, "product_id": 32768,
    ]
}
