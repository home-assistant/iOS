import HAKit
import SwiftUI

/// A small home for previews: a few rooms on two floors, with enough in them to draw every card the
/// home dashboard uses.
@MainActor
public enum DashboardPreviewFixtures {
    public static func entity(_ entityId: String, _ state: String, _ attributes: [String: Any] = [:]) -> HAEntity? {
        try? HAEntity(
            entityId: entityId,
            state: state,
            lastChanged: Date(timeIntervalSince1970: 1_780_000_000),
            lastUpdated: Date(timeIntervalSince1970: 1_780_000_000),
            attributes: attributes,
            context: .init(id: entityId, userId: nil, parentId: nil)
        )
    }

    public static let entities: [HAEntity] = [
        entity("light.ceiling", "on", [
            "friendly_name": "Ceiling light",
            "brightness": 153,
            "supported_color_modes": ["brightness"],
        ]),
        entity("light.floor_lamp", "off", ["friendly_name": "Floor lamp", "supported_color_modes": ["onoff"]]),
        entity("climate.living_room", "heat", [
            "friendly_name": "Thermostat",
            "current_temperature": 21.5,
            "temperature": 22,
            "supported_features": 1,
            "min_temp": 7,
            "max_temp": 30,
        ]),
        entity("cover.blinds", "open", [
            "friendly_name": "Blinds",
            "current_position": 60,
            "supported_features": 15,
            "device_class": "blind",
        ]),
        entity("fan.ceiling", "on", ["friendly_name": "Ceiling fan", "percentage": 50, "supported_features": 1]),
        entity("lock.front_door", "locked", ["friendly_name": "Front door"]),
        entity("alarm_control_panel.home", "disarmed", ["friendly_name": "Alarm", "supported_features": 3]),
        entity("media_player.speaker", "playing", [
            "friendly_name": "Kitchen speaker",
            "media_title": "Night Drive",
            "media_artist": "The Midnight",
        ]),
        entity("sensor.living_room_temperature", "21.5", [
            "friendly_name": "Living room temperature",
            "device_class": "temperature",
            "unit_of_measurement": "°C",
        ]),
        entity("sensor.living_room_humidity", "48", [
            "friendly_name": "Living room humidity",
            "device_class": "humidity",
            "unit_of_measurement": "%",
        ]),
        entity("sensor.remote_battery", "12", [
            "friendly_name": "Remote battery",
            "device_class": "battery",
            "unit_of_measurement": "%",
        ]),
        entity("switch.coffee_machine", "on", ["friendly_name": "Coffee machine"]),
        entity("weather.home", "sunny", ["friendly_name": "Home", "temperature": 18, "temperature_unit": "°C"]),
        entity("zone.home", "1", ["friendly_name": "Home"]),
        entity("sensor.printer_ink", "40", ["friendly_name": "Printer ink", "unit_of_measurement": "%"]),
    ].compactMap { $0 }

    public static let hass = HomeAssistantSnapshot(
        states: entities.map { entity in
            DashboardEntityState(
                entityId: entity.entityId,
                state: entity.state,
                attributes: HADashboardValue(any: entity.attributes.dictionary).objectValue ?? [:]
            )
        },
        entities: [
            .init(entityId: "light.ceiling", areaId: "living_room"),
            .init(entityId: "light.floor_lamp", areaId: "living_room"),
            .init(entityId: "climate.living_room", areaId: "living_room"),
            .init(entityId: "cover.blinds", areaId: "living_room"),
            .init(entityId: "fan.ceiling", areaId: "bedroom"),
            .init(entityId: "lock.front_door", areaId: "hallway"),
            .init(entityId: "alarm_control_panel.home", areaId: "hallway"),
            .init(entityId: "media_player.speaker", areaId: "kitchen"),
            .init(entityId: "sensor.living_room_temperature", areaId: "living_room"),
            .init(entityId: "sensor.living_room_humidity", areaId: "living_room"),
            .init(entityId: "sensor.remote_battery", deviceId: "remote"),
            .init(entityId: "switch.coffee_machine", deviceId: "coffee", name: "Power", hasEntityName: true),
            .init(entityId: "weather.home"),
            .init(entityId: "sensor.printer_ink", deviceId: "printer", name: "Ink", hasEntityName: true),
        ],
        devices: [
            .init(id: "remote", name: "Remote", areaId: "living_room"),
            .init(id: "coffee", name: "Coffee machine", areaId: "kitchen"),
            .init(id: "printer", name: "Printer"),
        ],
        areas: [
            .init(
                areaId: "living_room",
                name: "Living room",
                icon: "mdi:sofa",
                floorId: "ground",
                temperatureEntityId: "sensor.living_room_temperature",
                humidityEntityId: "sensor.living_room_humidity"
            ),
            .init(areaId: "kitchen", name: "Kitchen", icon: "mdi:silverware-fork-knife", floorId: "ground"),
            .init(areaId: "hallway", name: "Hallway", floorId: "ground"),
            .init(areaId: "bedroom", name: "Bedroom", icon: "mdi:bed", floorId: "first"),
            .init(areaId: "attic", name: "Attic"),
        ],
        floors: [
            .init(floorId: "ground", name: "Ground floor", level: 0),
            .init(floorId: "first", name: "First floor", level: 1),
        ],
        panels: ["light", "climate", "security", "maintenance", "home"],
        user: DashboardUser(id: "user", name: "Bruno", isAdmin: true)
    )

    /// Icons for the preview home's entities: the entity's own, else its kind's. The app gives
    /// each entity the icon the frontend would; a few by domain are enough for a preview.
    public static let describer: DashboardEntityDescriber = {
        var describer = DashboardEntityDescriber()
        describer.domainIcon = icon(of:)
        describer.icon = { entity in
            if let icon = entity.attributes.dictionary["icon"] as? String {
                return MaterialDesignIcons(serversideValueNamed: icon, fallback: .helpCircleOutlineIcon)
            }
            switch entity.attributes.dictionary["device_class"] as? String {
            case "temperature": return .thermometerIcon
            case "humidity": return .waterPercentIcon
            case "battery": return .batteryIcon
            default: return Domain(rawValue: entity.domain).map(icon(of:)) ?? .helpCircleOutlineIcon
            }
        }
        return describer
    }()

    /// A domain's icon, for the domains the preview home and the tests have.
    public static func icon(of domain: Domain) -> MaterialDesignIcons {
        switch domain {
        case .light: .lightbulbIcon
        case .climate: .thermostatIcon
        case .cover: .windowShutterIcon
        case .fan: .fanIcon
        case .lock: .lockIcon
        case .alarmControlPanel: .shieldHomeIcon
        case .mediaPlayer: .speakerIcon
        case .switch: .toggleSwitchIcon
        case .weather: .weatherSunnyIcon
        case .zone: .mapMarkerRadiusIcon
        case .person: .accountIcon
        case .vacuum: .robotVacuumIcon
        case .lawnMower: .robotMowerIcon
        case .counter: .counterIcon
        case .number: .rayVertexIcon
        case .select: .formatListBulletedIcon
        case .calendar: .calendarIcon
        case .todo: .clipboardListIcon
        case .update: .packageUpIcon
        default: .eyeIcon
        }
    }

    /// A context over the preview home. Taps go nowhere.
    public static let context: DashboardContext = {
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: entities),
            describer: describer
        )
        context.connectRenderer()
        context.repairsCount = 1
        context.discoveredDevicesCount = 0
        // Made-up history, for the charts of the cards that show the past.
        context.loadStateHistory = { entityId, hours in
            context.states.entity(entityId).map { stateHistory(of: $0, hours: hours, until: Date()) } ?? []
        }
        context.loadStatisticsDuringPeriod = { request in
            request.statisticIds.reduce(into: [:]) { loaded, statisticId in
                if let entity = context.states.entity(statisticId) {
                    loaded[statisticId] = statistics(of: entity, request: request, until: Date())
                }
            }
        }
        context.loadStatisticDuringPeriod = { request in
            context.states.entity(request.statisticId).map { statistic(of: $0, until: Date()) }
        }
        return context
    }()

    public static let resolver = HADashboardStrategyResolver(hass: hass)

    /// The home dashboard's overview for the preview home.
    public static var overview: HADashboardView {
        view(atPath: "overview")
    }

    /// A view of the home dashboard for the preview home, generated as the app would.
    public static func view(atPath path: String) -> HADashboardView {
        let options: HADashboardValue = [
            "type": "home",
            "home_panel": true,
            "favorite_entities": ["light.ceiling", "climate.living_room", "lock.front_door"],
            "hide_suggested_entities": true,
        ]
        let dashboard = resolver.homeDashboard(options: options)
        return resolver.view(dashboard.view(atPath: path) ?? dashboard.views[0])
    }

    /// The first card of a type in a view of the preview home.
    public static func card(type: String, inViewAtPath path: String = "overview") -> HADashboardCard? {
        let view = view(atPath: path)
        let sections = view.sections + (view.sidebar?.sections ?? [])
        return (sections.flatMap(\.cards) + view.cards).first { $0.type == type }
    }

    public static func tile(_ entityId: String, features: [String] = []) -> HADashboardTileCard {
        HADashboardTileCard(entity: entityId, features: features.map(HADashboardCardFeature.init(type:)))
    }

    public static func homeSummary(_ summary: String) -> HADashboardHomeSummaryCard {
        HADashboardHomeSummaryCard(value: ["summary": .string(summary)])
    }

    public static let shortcut = HADashboardShortcutCard(value: [
        "label": "Energy",
        "icon": "mdi:lightning-bolt",
        "color": "amber",
        "tap_action": ["action": "navigate", "navigation_path": "/energy"],
    ])

    public static let systemSummary = HADashboardSystemSummaryCard(value: [:])

    public static let headingButtonBadge = HADashboardHeadingBadge(value: [
        "type": "button",
        "icon": "mdi:power",
        "color": "orange",
        "text": "On",
    ])

    /// A card written in YAML, for a preview that wants one particular configuration.
    public static func card(yaml: String) -> HADashboardCard {
        (try? HADashboardParser.card(yaml: yaml)) ?? HADashboardParser.card(from: ["type": "error"])
    }
}
