#if os(watchOS)
import Foundation
import HADashboardKit
import HADashboardStrategiesKit
import HAIconicKit
import HAKit

/// A small home for previews, tests and the demo app: the frontend's home dashboard, generated of a few
/// areas and entities.
@MainActor
public enum WatchDashboardPreviewFixtures {
    public static func entity(_ entityId: String, _ state: String, _ attributes: [String: Any] = [:]) -> HAEntity {
        // swiftlint:disable:next force_try
        try! HAEntity(
            entityId: entityId,
            state: state,
            lastChanged: Date(timeIntervalSince1970: 1_780_000_000),
            lastUpdated: Date(timeIntervalSince1970: 1_780_000_000),
            attributes: attributes,
            context: .init(id: entityId, userId: nil, parentId: nil)
        )
    }

    public static let entities = [
        entity(
            "light.ceiling",
            "on",
            ["friendly_name": "Ceiling light", "icon": "mdi:ceiling-light", "brightness": 153]
        ),
        entity("light.floor_lamp", "off", ["friendly_name": "Floor lamp", "icon": "mdi:floor-lamp"]),
        entity("lock.front_door", "locked", ["friendly_name": "Front door", "icon": "mdi:lock"]),
        entity("climate.living_room", "heat", [
            "friendly_name": "Thermostat", "icon": "mdi:thermostat", "temperature": 21, "current_temperature": 20.5,
        ]),
        entity("cover.blinds", "open", ["friendly_name": "Blinds", "icon": "mdi:blinds-open", "current_position": 60]),
        entity("scene.movie", "unknown", ["friendly_name": "Movie night", "icon": "mdi:movie-open"]),
        entity("sensor.temperature", "20.5", [
            "friendly_name": "Temperature", "icon": "mdi:thermometer", "device_class": "temperature",
            "unit_of_measurement": "°C",
        ]),
    ]

    public static let hass = HomeAssistantSnapshot(
        states: entities.map { DashboardEntityState(entityId: $0.entityId, state: $0.state, attributes: [:]) },
        entities: entities.map { DashboardEntityRegistryEntry(entityId: $0.entityId, areaId: "living_room") },
        areas: [
            DashboardArea(
                areaId: "living_room", name: "Living room", icon: "mdi:sofa", temperatureEntityId: "sensor.temperature"
            ),
            DashboardArea(areaId: "kitchen", name: "Kitchen", icon: "mdi:silverware-fork-knife"),
            DashboardArea(areaId: "bedroom", name: "Bedroom", icon: "mdi:bed"),
        ],
        panels: ["light", "climate", "security"],
        user: DashboardUser(id: "user", name: "Ada", isAdmin: true)
    )

    public static let context: DashboardContext = {
        // Which icon an entity has is its host's to say: here, the one written on it.
        var describer = DashboardEntityDescriber()
        describer.icon = {
            MaterialDesignIcons(serversideValueNamed: $0.attributes.icon ?? "", fallback: .bookmarkIcon)
        }
        return DashboardContext(hass: hass, states: DashboardStateStore(entities: entities), describer: describer)
    }()

    /// The home dashboard's overview of this home.
    public static let home: HADashboardView = {
        let resolver = HADashboardStrategyResolver(hass: hass)
        let options: HADashboardValue = [
            "type": "home", "home_panel": true,
            "favorite_entities": ["light.ceiling", "scene.movie", "lock.front_door"],
        ]
        return resolver.view(resolver.homeDashboard(options: options).views[0])
    }()

    public static let view: HADashboardView = HADashboardParser.view(from: [
        "type": "sections",
        "badges": [["type": "entity", "entity": "sensor.temperature"]],
        "sections": [
            ["cards": [
                [
                    "type": "heading", "heading": "Living room", "icon": "mdi:sofa",
                    "badges": [["type": "entity", "entity": "sensor.temperature"]],
                ],
                ["type": "tile", "entity": "light.ceiling"],
                ["type": "tile", "entity": "light.floor_lamp"],
                ["type": "tile", "entity": "lock.front_door"],
                ["type": "tile", "entity": "climate.living_room"],
                ["type": "tile", "entity": "cover.blinds"],
            ]],
            ["cards": [
                ["type": "heading", "heading": "Not here"],
                ["type": "custom:mini-graph-card"],
            ]],
        ],
    ])
}
#endif
