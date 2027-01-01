import HADashboardUIKit
import SwiftUI

extension RegistriesPreviewFixtures {
    /// What a light of the preview home offers automations, by what it is offered as.
    private static func automations(
        _ kind: RegistriesDeviceAutomationKind,
        deviceId: String
    ) -> HADashboardValue {
        let types: [(type: String, isSecondary: Bool)] = switch kind {
        case .trigger: [("changed_states", false), ("turned_on", false), ("turned_off", false)]
        case .condition: [("is_on", false), ("is_off", false)]
        case .action:
            [
                ("toggle", false), ("turn_on", false), ("turn_off", false), ("brightness_increase", true),
                ("brightness_decrease", true), ("flash", true),
            ]
        }
        return .array(types.map { automation in
            [
                "device_id": .string(deviceId),
                "domain": "light",
                "entity_id": "light.ceiling",
                "type": .string(automation.type),
                "metadata": ["secondary": .bool(automation.isSecondary)],
            ]
        })
    }

    /// What lights call what they offer automations, as the server's `device_automation` words
    /// have it.
    static let deviceAutomationWords: [String: String] = [
        "component.light.device_automation.trigger_type.changed_states": "{entity_name} turned on or off",
        "component.light.device_automation.trigger_type.turned_on": "{entity_name} turned on",
        "component.light.device_automation.trigger_type.turned_off": "{entity_name} turned off",
        "component.light.device_automation.condition_type.is_on": "{entity_name} is on",
        "component.light.device_automation.condition_type.is_off": "{entity_name} is off",
        "component.light.device_automation.action_type.toggle": "Toggle {entity_name}",
        "component.light.device_automation.action_type.turn_on": "Turn on {entity_name}",
        "component.light.device_automation.action_type.turn_off": "Turn off {entity_name}",
        "component.light.device_automation.action_type.brightness_increase": "Increase {entity_name} brightness",
        "component.light.device_automation.action_type.brightness_decrease": "Decrease {entity_name} brightness",
        "component.light.device_automation.action_type.flash": "Flash {entity_name}",
    ]

    /// What the server answers a request about the devices, `nil` for any other.
    static func devicesAnswer(_ request: RegistriesServerRequest) -> HADashboardValue? {
        switch request {
        case let .deviceAutomations(kind, deviceId):
            return deviceId == "ceiling_light" ? automations(kind, deviceId: deviceId) : .array([])
        case let .linkedDevices(deviceId):
            return ["linked_devices": .array(deviceId == "ceiling_light" ? [.string("desk_bulb")] : [])]
        default:
            return nil
        }
    }
}
