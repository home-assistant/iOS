import HADashboardRuntimeKit
import HADashboardUIKit

/// The cards the previews and the snapshots of the editor's pages open.
enum DashboardConfigPreviewCards {
    static let tile: HADashboardValue = [
        "type": "tile",
        "entity": "light.ceiling",
        "features": [["type": "light-brightness"], ["type": "custom:mine"]],
        "visibility": [["condition": "state", "entity": "light.ceiling", "state": "on"]],
    ]
    static let entities: HADashboardValue = [
        "type": "entities",
        "title": "Living room",
        "footer": ["type": "graph", "entity": "sensor.living_room_temperature"],
        "entities": [
            "light.ceiling",
            ["entity": "climate.living_room", "name": "Heating"],
            ["type": "divider"],
            ["type": "attribute", "entity": "light.ceiling", "attribute": "brightness"],
        ],
    ]
    static let conditional: HADashboardValue = [
        "type": "conditional",
        "conditions": [
            ["condition": "state", "entity": "light.ceiling", "state": "on"],
            ["condition": "or", "conditions": [["condition": "screen", "media_query": "(min-width: 768px)"]]],
        ],
        "card": ["type": "tile", "entity": "light.ceiling"],
    ]
    static let stack: HADashboardValue = [
        "type": "vertical-stack",
        "cards": [
            ["type": "tile", "entity": "light.ceiling"],
            ["type": "heading", "heading": "Kitchen"],
        ],
    ]
    static let custom: HADashboardValue = ["type": "custom:mine", "entity": "light.ceiling"]
}
