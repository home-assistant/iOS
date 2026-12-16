import Foundation
import HADashboardKit

/// Generates the view of the devices that are in no area, one list of entities per device. A port
/// of the frontend's `home-other-devices-view-strategy`.
enum HomeOtherDevicesViewStrategy {
    static let type = "home-other-devices"
    static let path = "other-devices"

    static func generate(
        config: HADashboardValue,
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings
    ) -> HADashboardValue {
        let isHomePanel = config["home_panel"]?.boolValue ?? false
        let isAdmin = hass.user?.isAdmin ?? false
        let entities = HomeOtherDevices.filters.find(among: hass.entityIds, in: hass)

        // Grouped by device, in the order each device is first met. Entities without a device are
        // helpers and the like, and are not shown here.
        var deviceOrder: [String] = []
        var entitiesByDevice: [String: [String]] = [:]
        for entityId in entities {
            guard let device = hass.context(of: entityId).device else {
                continue
            }
            if entitiesByDevice[device.id] == nil {
                deviceOrder.append(device.id)
            }
            entitiesByDevice[device.id, default: []].append(entityId)
        }

        var sections: [HADashboardValue] = []
        for deviceId in deviceOrder {
            let primary = (entitiesByDevice[deviceId] ?? []).filter {
                HomeOtherDevices.primaryFilter.matches($0, in: hass)
            }
            guard !primary.isEmpty, let device = hass.devices[deviceId] else {
                continue
            }
            let assignArea: HADashboardValue = [
                "type": "button",
                "icon": "mdi:home-plus",
                "text": .string(strings.assignArea),
                "tap_action": [
                    "action": "fire-dom-event",
                    "home_panel": ["type": "assign_area", "device_id": .string(device.id)],
                ],
            ]
            let heading: HADashboardValue = [
                "type": "heading",
                "heading": .string(device.displayName ?? strings.unnamedDevice),
                "tap_action": isAdmin
                    ? ["action": "navigate", "navigation_path": .string("/config/devices/device/\(device.id)")]
                    : ["action": "none"],
                "badges": isHomePanel && isAdmin ? [assignArea] : [],
            ]
            let list: HADashboardValue = [
                "type": "entities",
                "entities": .array(primary.map { ["entity": .string($0), "name": ["type": "entity"]] }),
            ]
            sections.append(["type": "grid", "cards": [heading, list]])
        }

        guard !sections.isEmpty else {
            return [
                "type": "panel",
                "cards": [[
                    "type": "empty-state",
                    "icon": "mdi:check-all",
                    "content_only": true,
                    "title": .string(strings.allOrganizedTitle),
                    "content": .string(strings.allOrganizedContent),
                ]],
            ]
        }

        // A single section takes the full width, so the header above it is not a narrow column.
        if sections.count == 1 {
            sections[0] = sections[0].merging(["column_span": 2])
        }

        return [
            "type": "sections",
            "header": ["badges_position": "bottom"],
            "max_columns": .number(Double(min(max(sections.count, 2), 3))),
            "sections": .array(sections),
        ]
    }
}
