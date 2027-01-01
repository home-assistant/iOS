#if os(tvOS)
import Foundation
import HAKit

/// A small home for previews, tests and the demo app.
@MainActor
public enum TVDashboardPreviewFixtures {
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
        entity("light.ceiling", "on", [
            "friendly_name": "Ceiling light", "icon": "mdi:ceiling-light", "brightness": 153,
            "supported_color_modes": ["brightness"],
        ]),
        entity("light.floor_lamp", "off", ["friendly_name": "Floor lamp", "icon": "mdi:floor-lamp"]),
        entity("lock.front_door", "locked", ["friendly_name": "Front door", "icon": "mdi:lock"]),
        entity("climate.living_room", "heat", [
            "friendly_name": "Thermostat", "icon": "mdi:thermostat", "temperature": 21, "current_temperature": 20.5,
            "min_temp": 7, "max_temp": 30, "hvac_modes": ["off", "heat"],
        ]),
        entity("cover.blinds", "open", ["friendly_name": "Blinds", "icon": "mdi:blinds-open", "current_position": 60]),
        entity("media_player.speaker", "playing", [
            "friendly_name": "Kitchen speaker", "icon": "mdi:speaker", "media_title": "Night Drive",
            "media_artist": "The Midnight",
            "media_content_type": "music", "volume_level": 0.4, "supported_features": 4 | 1 | 16 | 32,
        ]),
        entity("sensor.temperature", "20.5", [
            "friendly_name": "Temperature", "icon": "mdi:thermometer", "device_class": "temperature",
            "unit_of_measurement": "°C",
        ]),
        entity("sensor.kitchen", "19.1", [
            "friendly_name": "Kitchen", "icon": "mdi:thermometer", "device_class": "temperature",
            "unit_of_measurement": "°C",
        ]),
        entity("todo.shopping", "4", ["friendly_name": "Shopping list", "supported_features": 127]),
        entity("timer_list.kitchen", "3", ["friendly_name": "Kitchen timers", "supported_features": 63]),
        entity("calendar.holidays", "off", ["friendly_name": "Holidays"]),
        entity("calendar.family", "off", ["friendly_name": "Family"]),
        entity("sensor.heat_pump", "812.4", [
            "friendly_name": "Heat pump", "icon": "mdi:heat-pump", "device_class": "energy",
            "unit_of_measurement": "kWh",
        ]),
    ] + ["oven": "820", "washer": "0.46", "fridge": "210"].sorted { $0.key < $1.key }.map { name, power in
        entity("sensor.\(name)", power, [
            "friendly_name": name.capitalized, "icon": "mdi:flash", "device_class": "power",
            "unit_of_measurement": name == "washer" ? "kW" : "W",
        ])
    }

    public static let context: DashboardContext = {
        // Which icon an entity has is its host's to say: here, the one written on it.
        var describer = DashboardEntityDescriber()
        describer.icon = {
            MaterialDesignIcons(serversideValueNamed: $0.attributes.icon ?? "", fallback: .bookmarkIcon)
        }
        return DashboardContext(states: DashboardStateStore(entities: entities), describer: describer)
    }()

    public static let view: HADashboardView = HADashboardParser.view(from: [
        "type": "sections",
        "badges": [["type": "entity", "entity": "sensor.temperature"]],
        "sections": [
            ["cards": [
                ["type": "heading", "heading": "Living room", "icon": "mdi:sofa"],
                ["type": "tile", "entity": "light.ceiling"],
                ["type": "tile", "entity": "light.floor_lamp"],
                ["type": "tile", "entity": "lock.front_door"],
                ["type": "tile", "entity": "climate.living_room"],
                ["type": "tile", "entity": "cover.blinds"],
            ]],
            ["cards": [
                ["type": "heading", "heading": "Kitchen", "heading_style": "subtitle"],
                ["type": "media-control", "entity": "media_player.speaker"],
                ["type": "custom:mini-graph-card"],
            ]],
        ],
    ])

    /// Every kind of card with a picture. Whoever shows it says what the pictures are.
    public static let picturesView: HADashboardView = HADashboardParser.view(from: [
        "type": "sections",
        "sections": [
            ["cards": [
                ["type": "heading", "heading": "Outside", "icon": "mdi:home-outline"],
                [
                    "type": "picture-glance", "title": "Front door", "image": "/local/porch.png",
                    "entities": ["lock.front_door", "light.ceiling", "cover.blinds", "sensor.temperature"],
                ],
                ["type": "picture", "image": "/local/hills.png", "alt_text": "Hills"],
            ]],
            ["cards": [
                ["type": "heading", "heading": "Ground floor", "icon": "mdi:floor-plan"],
                ["type": "picture-elements", "image": "/local/floorplan.png", "elements": [
                    ["type": "state-icon", "entity": "light.ceiling", "style": ["top": "30%", "left": "25%"]],
                    ["type": "state-icon", "entity": "light.floor_lamp", "style": ["top": "2%", "left": "60%"]],
                    ["type": "state-label", "entity": "sensor.temperature", "style": ["top": "60%", "left": "70%"]],
                    ["type": "state-icon", "entity": "lock.front_door", "style": ["top": "88%", "left": "45%"]],
                    ["type": "icon", "icon": "mdi:compass", "style": ["top": "10%", "left": "94%"]],
                    [
                        "type": "action-button", "title": "All off", "action": "light.turn_off",
                        "style": ["top": "90%", "left": "90%"],
                    ],
                ]],
            ]],
        ],
    ])

    /// Every kind of graph. Whoever shows it says what the server recorded.
    public static let graphsView: HADashboardView = HADashboardParser.view(from: [
        "type": "sections",
        "sections": [
            ["cards": [
                ["type": "heading", "heading": "Climate and power", "icon": "mdi:chart-line"],
                [
                    "type": "history-graph", "title": "Last 24 hours",
                    "entities": ["sensor.temperature", "sensor.kitchen", "lock.front_door", "climate.living_room"],
                ],
                [
                    "type": "statistics-graph", "title": "Heat pump, this week", "days_to_show": 7,
                    "period": "day", "chart_type": "bar", "stat_types": ["change"], "entities": ["sensor.heat_pump"],
                ],
                ["type": "statistic", "entity": "sensor.temperature", "stat_type": "mean"],
                ["type": "statistic", "entity": "sensor.heat_pump", "stat_type": "change", "name": "Heat pump"],
                [
                    "type": "distribution", "title": "Power right now",
                    "entities": ["sensor.oven", "sensor.washer", "sensor.fridge"],
                ],
                [
                    "type": "statistics-graph",
                    "title": "Range",
                    "days_to_show": 30,
                    "period": "day",
                    "stat_types": ["mean", "min", "max"],
                    "entities": ["sensor.temperature"],
                ],
                ["type": "history-graph", "title": "Nothing recorded", "entities": ["sensor.oven"]],
            ]],
        ],
    ])

    /// Calendars, lists and dates. Whoever shows it says what is on them.
    public static let listsView: HADashboardView = HADashboardParser.view(from: [
        "type": "sections",
        "sections": [
            ["cards": [
                ["type": "heading", "heading": "Kitchen", "icon": "mdi:silverware-fork-knife"],
                [
                    "type": "todo-list", "title": "Shopping list", "entity": "todo.shopping",
                    "grid_options": ["columns": 9],
                ],
                [
                    "type": "timer-list", "title": "Timers", "entity": "timer_list.kitchen",
                    "grid_options": ["columns": 9],
                ],
                ["type": "date"],
            ]],
            ["cards": [["type": "calendar", "entities": ["calendar.holidays", "calendar.family"]]]],
            ["cards": [
                [
                    "type": "calendar", "title": "Coming up", "initial_view": "listWeek",
                    "entities": ["calendar.holidays", "calendar.family"],
                ],
                ["type": "date", "title": "In Tokyo", "date_format": "full", "time_zone": "Asia/Tokyo"],
            ]],
        ],
    ])
}
#endif
