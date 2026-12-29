import Foundation
import HADashboardPanelsKit
import HAKit
@testable import HomeAssistant
@testable import Shared

/// A server with a few integrations of each kind, as "Add integration" reads it.
@MainActor
enum AddIntegrationStubServer {
    nonisolated static let descriptions: [String: Any] = [
        "core": [
            "integration": [
                "hue": ["name": "Philips Hue", "config_flow": true, "integration_type": "hub"],
                "sun": ["config_flow": true, "integration_type": "service", "single_config_entry": true],
                "apple": ["name": "Apple", "integrations": [
                    "apple_tv": ["name": "Apple TV", "config_flow": true, "integration_type": "device"],
                    "itunes": ["name": "Apple iTunes", "integration_type": "hub"],
                ]],
                "ikea": ["name": "IKEA", "iot_standards": ["zigbee", "matter"]],
                "matter": ["name": "Matter", "config_flow": true, "integration_type": "hub"],
                "zha": ["name": "Zigbee Home Automation", "config_flow": true, "integration_type": "hub"],
                "zwave_js": ["name": "Z-Wave", "config_flow": true, "integration_type": "hub"],
                "command_line": ["name": "Command Line", "integration_type": "hub"],
                "cloud": ["name": "Home Assistant Cloud", "integration_type": "system"],
                "raven": ["name": "Raven", "supported_by": "hue", "integration_type": "virtual"],
                "sonoff_zigbee": ["name": "Sonoff Zigbee", "supported_by": "zha", "integration_type": "virtual"],
            ] as [String: Any],
            "helper": [
                "template": ["name": "Template", "config_flow": true, "integration_type": "helper"],
            ],
            "translated_name": ["sun"],
        ] as [String: Any],
        "custom": [
            "integration": ["evcnet": ["name": "50five", "integration_type": "hub"]],
            "helper": [String: Any](),
        ] as [String: Any],
    ]

    /// - Parameters:
    ///   - components: what the server has loaded.
    ///   - entries: the domains with an entry, and whether the user disabled it.
    ///   - discovered: the integrations with a discovered device, and its name.
    ///   - readsEntries: whether the server answers when it is asked for the entries.
    static func viewModel(
        components: [String] = [],
        entries: [(domain: String, isDisabled: Bool)] = [],
        discovered: [(domain: String, name: String)] = [],
        readsEntries: Bool = true,
        readsDescriptions: Bool = true
    ) async -> (viewModel: NativeHomeViewModel, stub: NativeHomeStubServer) {
        let home = NativeHomeStubServer.homeReply(components: components)
        let stub = NativeHomeStubServer.install(reply: { request in
            switch request.type.command {
            case "integration/descriptions":
                return readsDescriptions ? HAData(value: descriptions) : nil
            case "frontend/get_translations":
                return HAData(value: ["resources": ["component.sun.title": "Sol"]])
            case "config_entries/get":
                let domain = request.data["domain"] as? String
                return readsEntries ? HAData(value: entries.filter { $0.domain == domain }.map { entry in
                    [
                        "entry_id": "entry-\(entry.domain)",
                        "domain": entry.domain,
                        "title": entry.domain,
                        "state": "loaded",
                        "disabled_by": entry.isDisabled ? "user" : NSNull(),
                    ] as [String: Any]
                }) : nil
            default:
                return home(request)
            }
        }, subscriptions: { request in
            guard request.type.command == "config_entries/flow/subscribe" else {
                return (nil, [])
            }
            return (nil, [HAData(value: discovered.enumerated().map { index, device in
                ["type": "added", "flow_id": "flow-\(index)", "flow": [
                    "flow_id": "flow-\(index)",
                    "handler": device.domain,
                    "context": ["source": "zeroconf", "title_placeholders": ["name": device.name]],
                ] as [String: Any]] as [String: Any]
            })])
        })
        return await (stub.loadedViewModel(), stub)
    }
}
