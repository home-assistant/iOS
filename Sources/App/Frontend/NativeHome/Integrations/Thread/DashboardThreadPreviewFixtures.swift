import Foundation
import HADashboardPanelsKit

/// The Thread networks of the preview server, shaped as the frontend's types
/// (`src/data/thread.ts`, `src/data/otbr.ts`).
@MainActor
enum DashboardThreadPreviewFixtures {
    static let otbrAddress = "aaaa000000000001"

    /// `thread/list_datasets`: the preferred network, and one whose credentials are only kept.
    static let datasets: [HADashboardValue] = [
        [
            "channel": 15, "created": "2026-10-02T09:12:00+00:00", "dataset_id": "01THREADHOME",
            "extended_pan_id": "1122334455667788", "network_name": "MyHome", "pan_id": "1a2b",
            "preferred_border_agent_id": "agent1", "preferred_extended_address": .string(otbrAddress),
            "preferred": true, "source": "Open Thread Border Router",
        ],
        [
            "channel": 25, "created": "2026-11-20T18:40:00+00:00", "dataset_id": "01THREADOLD",
            "extended_pan_id": "99aabbccddeeff00", "network_name": "OldNetwork", "pan_id": "beef", "preferred": false,
            "source": "manual",
        ],
    ]

    private static func router(
        _ key: String,
        name: String,
        address: String,
        network: String,
        panId: String,
        vendor: String,
        model: String
    ) -> HADashboardValue {
        [
            "type": "router_discovered", "key": .string(key),
            "data": [
                "instance_name": .string(name), "addresses": ["192.0.2.10"], "border_agent_id": .string("agent-\(key)"),
                "brand": .string(vendor.lowercased()), "extended_address": .string(address),
                "extended_pan_id": .string(panId),
                "model_name": .string(model), "network_name": .string(network), "server": .string("\(key).local."),
                "thread_version": "1.3.0", "unconfigured": false, "vendor_name": .string(vendor),
            ],
        ]
    }

    /// `thread/discover_routers`' messages: two border routers on the preferred network, one on
    /// a neighbour's.
    static let routerMessages: [HADashboardValue] = [
        router(
            "otbr",
            name: "Home Assistant SkyConnect",
            address: otbrAddress,
            network: "MyHome",
            panId: "1122334455667788",
            vendor: "HomeAssistant",
            model: "OpenThreadBorderRouter"
        ),
        router(
            "homepod",
            name: "Living Room",
            address: "bbbb000000000002",
            network: "MyHome",
            panId: "1122334455667788",
            vendor: "Apple",
            model: "HomePod mini"
        ),
        router(
            "nest",
            name: "Nest Hub",
            address: "cccc000000000003",
            network: "NEST-PAN-1234",
            panId: "0f0e0d0c0b0a0908",
            vendor: "Google",
            model: "Nest Hub (2nd gen)"
        ),
    ]

    /// `otbr/info`, by extended address.
    static let otbrInfo: HADashboardValue = [
        .init(otbrAddress): [
            "active_dataset_tlvs": "0e080000000000010000000300000f35060004001fffe0", "border_agent_id": "agent-otbr",
            "channel": 15, "extended_address": .string(otbrAddress), "extended_pan_id": "1122334455667788",
            "url": "http://core-openthread-border-router:8081",
        ],
    ]
}
