import HADashboardUIKit
import HAKit
import SwiftUI

/// What ``DashboardPanelsPreviewHost`` answers the settings' pages about the home's registries
/// with: the preview home's devices and entities in full, with the integrations that provide them,
/// its automations, scenes, scripts and helpers, labels, categories, tags, people, zones and users.
///
/// The context of ``context`` holds the same home, with the states of those automations, scenes,
/// scripts and helpers, and the registries cut down to what the frontend keeps of them.
@MainActor
public enum DashboardConfigPreviewFixtures {
    /// When the fixture's automations last ran, scenes were activated and tags scanned: some
    /// minutes before the fixtures were made, so that pages saying "2 hours ago" say it whenever
    /// they are drawn.
    static let now = Date()

    private static func ago(minutes: Double) -> String {
        ISO8601DateFormatter().string(from: now.addingTimeInterval(-minutes * 60))
    }

    private static func iso(minutesBefore minutes: Double) -> HADashboardValue {
        .string(ago(minutes: minutes))
    }

    // MARK: - Registries

    public static let configEntries: HADashboardValue = [
        [
            "entry_id": "hue",
            "domain": "hue",
            "title": "Hue Bridge",
            "source": "zeroconf",
            "state": "loaded",
            "supports_options": true,
        ],
        [
            "entry_id": "zha",
            "domain": "zha",
            "title": "ZBDongle-E",
            "source": "usb",
            "state": "loaded",
            "supports_options": true,
        ],
        ["entry_id": "cast", "domain": "cast", "title": "Google Cast", "source": "user", "state": "loaded"],
        [
            "entry_id": "shelly",
            "domain": "shelly",
            "title": "Coffee plug",
            "source": "zeroconf",
            "state": "setup_retry",
            "reason": "Device unreachable",
        ],
        ["entry_id": "met", "domain": "met", "title": "Home", "source": "onboarding", "state": "loaded"],
        ["entry_id": "ipp", "domain": "ipp", "title": "HP OfficeJet 8010", "source": "zeroconf", "state": "loaded"],
        [
            "entry_id": "template",
            "domain": "template",
            "title": "Outdoor comfort",
            "source": "user",
            "state": "loaded",
            "supports_options": true,
        ],
        [
            "entry_id": "tts",
            "domain": "google_translate",
            "title": "Google Translate text-to-speech",
            "source": "user",
            "state": "not_loaded",
            "disabled_by": "user",
        ],
        [
            "entry_id": "esphome",
            "domain": "esphome",
            "title": "Garden sensor",
            "source": "ignore",
            "state": "not_loaded",
        ],
    ]

    /// The entries of the integrations that make helpers.
    public static let helperConfigEntries: HADashboardValue = [
        [
            "entry_id": "template",
            "domain": "template",
            "title": "Outdoor comfort",
            "source": "user",
            "state": "loaded",
            "supports_options": true,
        ],
    ]

    public static let devices: HADashboardValue = [
        [
            "id": "hue_bridge",
            "name": "Hue Bridge",
            "manufacturer": "Signify Netherlands B.V.",
            "model": "BSB002",
            "sw_version": "1.65.1965088030",
            "area_id": "hallway",
            "config_entries": ["hue"],
            "primary_config_entry": "hue",
            "connections": [["mac", "00:17:88:01:02:03"]],
            "configuration_url": "http://192.168.0.20",
        ],
        [
            "id": "ceiling_light",
            "name": "Hue color lamp 1",
            "name_by_user": "Ceiling light",
            "manufacturer": "Signify Netherlands B.V.",
            "model": "Hue color lamp",
            "model_id": "LCT015",
            "sw_version": "1.104.2",
            "area_id": "living_room",
            "via_device_id": "hue_bridge",
            "config_entries": ["hue"],
            "primary_config_entry": "hue",
            "labels": ["energy_saving"],
        ],
        [
            "id": "floor_lamp",
            "name": "Floor lamp",
            "manufacturer": "Signify Netherlands B.V.",
            "model": "Hue white ambiance",
            "sw_version": "1.104.2",
            "area_id": "living_room",
            "via_device_id": "hue_bridge",
            "config_entries": ["hue"],
            "primary_config_entry": "hue",
        ],
        [
            "id": "zha_coordinator",
            "name": "ZBDongle-E",
            "manufacturer": "ITead",
            "model": "Sonoff Zigbee 3.0 USB Dongle Plus V2",
            "sw_version": "7.4.4.0",
            "area_id": "hallway",
            "config_entries": ["zha"],
            "primary_config_entry": "zha",
        ],
        [
            "id": "remote",
            "name": "Remote",
            "manufacturer": "IKEA of Sweden",
            "model": "TRADFRI remote control",
            "sw_version": "2.4.5",
            "area_id": "living_room",
            "via_device_id": "zha_coordinator",
            "config_entries": ["zha"],
            "primary_config_entry": "zha",
        ],
        [
            "id": "desk_bulb",
            "name": "Desk bulb",
            "manufacturer": "IKEA of Sweden",
            "model": "TRADFRI bulb E27 WW",
            "sw_version": "1.2.0",
            "area_id": "bedroom",
            "via_device_id": "zha_coordinator",
            "config_entries": ["zha"],
            "primary_config_entry": "zha",
            "serial_number": "0x000d6ffffe1a2b3c",
        ],
        [
            "id": "coffee",
            "name": "Coffee machine",
            "manufacturer": "Shelly",
            "model": "Plug S",
            "model_id": "SHPLG-S",
            "sw_version": "20230913-112003",
            "area_id": "kitchen",
            "config_entries": ["shelly"],
            "primary_config_entry": "shelly",
            "labels": ["energy_saving"],
        ],
        [
            "id": "speaker",
            "name": "Kitchen speaker",
            "manufacturer": "Google Inc.",
            "model": "Google Nest Audio",
            "area_id": "kitchen",
            "config_entries": ["cast"],
            "primary_config_entry": "cast",
        ],
        [
            "id": "printer",
            "name": "Printer",
            "manufacturer": "HP",
            "model": "OfficeJet 8010",
            "config_entries": ["ipp"],
            "primary_config_entry": "ipp",
        ],
        [
            "id": "forecast",
            "name": "Forecast",
            "manufacturer": "Met.no",
            "model": "Forecast",
            "entry_type": "service",
            "config_entries": ["met"],
            "primary_config_entry": "met",
        ],
        [
            "id": "old_plug",
            "name": "Old plug",
            "manufacturer": "Shelly",
            "model": "Plug",
            "area_id": "attic",
            "config_entries": ["shelly"],
            "primary_config_entry": "shelly",
            "disabled_by": "user",
        ],
    ]

    private static func entity(
        _ entityId: String,
        _ platform: String,
        device: String? = nil,
        area: String? = nil,
        name: String? = nil,
        originalName: String? = nil,
        entry: String? = nil,
        category: String? = nil,
        disabledBy: String? = nil,
        hiddenBy: String? = nil,
        labels: [String] = [],
        categories: [String: String] = [:]
    ) -> HADashboardValue {
        var value: [String: HADashboardValue] = [
            "entity_id": .string(entityId),
            "platform": .string(platform),
            "unique_id": .string("\(entityId)-unique"),
            "has_entity_name": .bool(device != nil),
            "labels": .array(labels.map(HADashboardValue.string)),
            "categories": .object(categories.mapValues(HADashboardValue.string)),
        ]
        value["device_id"] = device.map(HADashboardValue.string)
        value["area_id"] = area.map(HADashboardValue.string)
        value["name"] = name.map(HADashboardValue.string)
        value["original_name"] = originalName.map(HADashboardValue.string)
        value["config_entry_id"] = entry.map(HADashboardValue.string)
        value["entity_category"] = category.map(HADashboardValue.string)
        value["disabled_by"] = disabledBy.map(HADashboardValue.string)
        value["hidden_by"] = hiddenBy.map(HADashboardValue.string)
        return .object(value)
    }

    public static let entities: HADashboardValue = [
        entity("light.ceiling", "hue", device: "ceiling_light", entry: "hue"),
        entity(
            "sensor.ceiling_light_power",
            "hue",
            device: "ceiling_light",
            originalName: "Power",
            entry: "hue",
            disabledBy: "integration"
        ),
        entity("light.floor_lamp", "hue", device: "floor_lamp", entry: "hue"),
        entity("climate.living_room", "demo", area: "living_room", originalName: "Thermostat"),
        entity("cover.blinds", "demo", area: "living_room", originalName: "Blinds"),
        entity("fan.ceiling", "demo", area: "bedroom", originalName: "Ceiling fan"),
        entity("lock.front_door", "demo", area: "hallway", originalName: "Front door", labels: ["security"]),
        entity("alarm_control_panel.home", "manual", area: "hallway", originalName: "Alarm", labels: ["security"]),
        entity("media_player.speaker", "cast", device: "speaker", entry: "cast"),
        entity("sensor.living_room_temperature", "demo", area: "living_room", originalName: "Living room temperature"),
        entity("sensor.living_room_humidity", "demo", area: "living_room", originalName: "Living room humidity"),
        entity(
            "sensor.remote_battery",
            "zha",
            device: "remote",
            originalName: "Battery",
            entry: "zha",
            category: "diagnostic"
        ),
        entity(
            "select.remote_startup",
            "zha",
            device: "remote",
            originalName: "Start-up behavior",
            entry: "zha",
            category: "config"
        ),
        entity("switch.coffee_machine", "shelly", device: "coffee", name: "Power", entry: "shelly"),
        entity("sensor.coffee_machine_energy", "shelly", device: "coffee", originalName: "Energy", entry: "shelly"),
        entity("weather.home", "met", device: "forecast", entry: "met"),
        entity("sensor.printer_ink", "ipp", device: "printer", name: "Ink", entry: "ipp"),
        entity(
            "update.desk_bulb_firmware",
            "zha",
            device: "desk_bulb",
            originalName: "Firmware",
            entry: "zha",
            category: "config"
        ),
        entity(
            "sensor.desk_bulb_rssi",
            "zha",
            device: "desk_bulb",
            originalName: "RSSI",
            entry: "zha",
            category: "diagnostic",
            hiddenBy: "integration"
        ),
        entity("update.home_assistant_core_update", "hassio", originalName: "Home Assistant Core Update"),
        entity(
            "automation.morning_lights",
            "automation",
            area: "living_room",
            originalName: "Morning lights",
            labels: ["energy_saving"],
            categories: ["automation": "lighting"]
        ),
        entity(
            "automation.leave_home",
            "automation",
            originalName: "Turn everything off when leaving",
            categories: ["automation": "presence"]
        ),
        entity("automation.low_battery", "automation", originalName: "Low battery alert"),
        entity("scene.movie_night", "homeassistant", area: "living_room", originalName: "Movie night"),
        entity("scene.dinner", "homeassistant", originalName: "Dinner"),
        entity("script.goodnight", "script", originalName: "Good night"),
        entity("script.coffee", "script", device: "coffee", originalName: "Make coffee"),
        entity("input_boolean.guest_mode", "input_boolean", originalName: "Guest mode"),
        entity("input_number.target_temperature", "input_number", originalName: "Target temperature"),
        entity("timer.laundry", "timer", area: "attic", originalName: "Laundry"),
        entity("counter.coffees", "counter", area: "kitchen", originalName: "Coffees today"),
        entity("sensor.outdoor_comfort", "template", originalName: "Outdoor comfort", entry: "template"),
    ]

    public static let labels: HADashboardValue = [
        [
            "label_id": "energy_saving",
            "name": "Energy saving",
            "icon": "mdi:leaf",
            "color": "green",
            "description": "Things that help use less energy",
        ],
        ["label_id": "security", "name": "Security", "icon": "mdi:shield-home", "color": "red"],
        ["label_id": "holiday", "name": "Holiday", "color": "amber", "description": "Only while we are away"],
    ]

    public static let categories: HADashboardValue = [
        ["category_id": "lighting", "name": "Lighting", "icon": "mdi:lightbulb"],
        ["category_id": "presence", "name": "Presence", "icon": "mdi:home-account"],
    ]

    public static let tags: HADashboardValue = [
        ["id": "front-door-tag", "name": "Front door", "last_scanned": iso(minutesBefore: 90), "device_id": "speaker"],
        ["id": "3f2b0c1e-bedside", "description": "On the bedside table"],
    ]

    public static let persons: HADashboardValue = [
        "storage": [
            [
                "id": "bruno",
                "name": "Bruno",
                "user_id": "user_bruno",
                "device_trackers": ["device_tracker.bruno_phone"],
            ],
            ["id": "anna", "name": "Anna", "user_id": "user_anna"],
        ],
        "config": [
            ["id": "guest", "name": "Guest"],
        ],
    ]

    public static let zones: HADashboardValue = [
        ["id": "office", "name": "Office", "icon": "mdi:briefcase", "latitude": 52.37, "longitude": 4.9, "radius": 100],
        [
            "id": "gym",
            "name": "Gym",
            "icon": "mdi:dumbbell",
            "latitude": 52.35,
            "longitude": 4.88,
            "radius": 50,
            "passive": true,
        ],
    ]

    public static let users: HADashboardValue = [
        [
            "id": "user_bruno",
            "name": "Bruno",
            "username": "bruno",
            "is_owner": true,
            "is_active": true,
            "local_only": false,
            "system_generated": false,
            "group_ids": ["system-admin"],
        ],
        [
            "id": "user_anna",
            "name": "Anna",
            "username": "anna",
            "is_owner": false,
            "is_active": true,
            "local_only": true,
            "system_generated": false,
            "group_ids": ["system-users"],
        ],
        [
            "id": "user_guest",
            "name": "Guest",
            "username": "guest",
            "is_owner": false,
            "is_active": false,
            "local_only": false,
            "system_generated": false,
            "group_ids": ["system-read-only"],
        ],
        [
            "id": "user_supervisor",
            "name": "Supervisor",
            "is_owner": false,
            "is_active": true,
            "local_only": false,
            "system_generated": true,
            "group_ids": ["system-admin"],
        ],
    ]

    /// What `search/related` says of an item.
    public static func related(_ type: RelatedItemType, id: String) -> HADashboardValue {
        switch (type, id) {
        case (.area, "living_room"):
            [
                "automation": ["automation.morning_lights", "automation.leave_home"],
                "scene": ["scene.movie_night"],
                "script": ["script.goodnight"],
            ]
        case (.device, "coffee"):
            ["automation": ["automation.leave_home"], "script": ["script.coffee"]]
        case (.device, "ceiling_light"):
            ["automation": ["automation.morning_lights"], "scene": ["scene.movie_night"]]
        case (.automationBlueprint, "homeassistant/motion_light.yaml"):
            ["automation": ["automation.morning_lights"]]
        default:
            [:]
        }
    }

    /// What `automation/config` and `script/config` answer with.
    public static func configuration(of entityId: String) -> HADashboardValue {
        switch entityId {
        case "automation.morning_lights":
            ["config": [
                "id": "1700000000001", "alias": "Morning lights",
                "description": "Turns the living room lights on at sunrise on weekdays.",
                "mode": "single",
            ]]
        case "script.goodnight":
            ["config": ["alias": "Good night", "description": "Locks the doors and turns every light off.",
                        "mode": "single"]]
        default:
            ["config": [:]]
        }
    }

    /// The home's areas, as the context has them.
    private static var areas: HADashboardValue {
        .array(DashboardPreviewFixtures.hass.areas.map { area in
            var entry: [String: HADashboardValue] = ["area_id": .string(area.areaId), "name": .string(area.name)]
            entry["icon"] = area.icon.map(HADashboardValue.string)
            entry["floor_id"] = area.floorId.map(HADashboardValue.string)
            entry["picture"] = area.picture.map(HADashboardValue.string)
            entry["temperature_entity_id"] = area.temperatureEntityId.map(HADashboardValue.string)
            entry["humidity_entity_id"] = area.humidityEntityId.map(HADashboardValue.string)
            return .object(entry)
        })
    }

    /// The home's floors, as the context has them.
    private static var floors: HADashboardValue {
        .array(DashboardPreviewFixtures.hass.floors.map { floor in
            var entry: [String: HADashboardValue] = ["floor_id": .string(floor.floorId), "name": .string(floor.name)]
            entry["icon"] = floor.icon.map(HADashboardValue.string)
            entry["level"] = floor.level.map { .number(Double($0)) }
            return .object(entry)
        })
    }

    /// What the server answers a request with.
    public static func answer(_ request: ConfigServerRequest) -> HADashboardValue {
        switch request {
        case .areas: areas
        case .floors: floors
        case .devices: devices
        case .entities: entities
        case let .configEntries(types): types == [.helper] ? helperConfigEntries : configEntries
        case .labels: labels
        case .categories: categories
        case .tags: tags
        case .persons: persons
        case .zones: zones
        case .users: users
        case let .related(type, id): related(type, id: id)
        case let .automationConfiguration(entityId), let .scriptConfiguration(entityId):
            configuration(of: entityId)
        }
    }

    // MARK: - The context

    /// The automations, scenes, scripts and helpers, besides the preview home's entities.
    public static let states: [HAEntity] = DashboardPanelsPreviewFixtures.entities + [
        DashboardPreviewFixtures.entity("automation.morning_lights", "on", [
            "friendly_name": "Morning lights", "id": "1700000000001", "mode": "single", "current": 0,
            "last_triggered": ago(minutes: 125),
        ]),
        DashboardPreviewFixtures.entity("automation.leave_home", "on", [
            "friendly_name": "Turn everything off when leaving", "id": "1700000000002", "mode": "single",
            "last_triggered": ago(minutes: 60 * 26),
        ]),
        DashboardPreviewFixtures.entity("automation.low_battery", "off", [
            "friendly_name": "Low battery alert", "id": "1700000000003", "mode": "queued",
        ]),
        DashboardPreviewFixtures.entity("scene.movie_night", ago(minutes: 60 * 50), [
            "friendly_name": "Movie night", "id": "1700000000010",
            "entity_id": ["light.ceiling", "light.floor_lamp", "cover.blinds"],
        ]),
        DashboardPreviewFixtures.entity("scene.dinner", "unknown", ["friendly_name": "Dinner", "id": "1700000000011"]),
        DashboardPreviewFixtures.entity("script.goodnight", "off", [
            "friendly_name": "Good night", "mode": "single", "last_triggered": ago(minutes: 60 * 10),
        ]),
        DashboardPreviewFixtures.entity("script.coffee", "off", ["friendly_name": "Make coffee", "mode": "single"]),
        DashboardPreviewFixtures.entity(
            "input_boolean.guest_mode",
            "off",
            ["friendly_name": "Guest mode", "editable": true]
        ),
        DashboardPreviewFixtures.entity("input_number.target_temperature", "21.0", [
            "friendly_name": "Target temperature", "editable": true, "min": 15, "max": 25, "step": 0.5,
            "unit_of_measurement": "°C",
        ]),
        DashboardPreviewFixtures.entity("timer.laundry", "idle", [
            "friendly_name": "Laundry", "editable": true, "duration": "1:30:00",
        ]),
        DashboardPreviewFixtures.entity("counter.coffees", "2", ["friendly_name": "Coffees today", "editable": false]),
        DashboardPreviewFixtures.entity("sensor.outdoor_comfort", "Pleasant", ["friendly_name": "Outdoor comfort"]),
        DashboardPreviewFixtures.entity("sensor.coffee_machine_energy", "1.2", [
            "friendly_name": "Coffee machine Energy", "unit_of_measurement": "kWh", "device_class": "energy",
        ]),
        DashboardPreviewFixtures.entity("select.remote_startup", "previous", [
            "friendly_name": "Remote Start-up behavior", "options": ["on", "off", "previous"],
        ]),
        DashboardPreviewFixtures.entity("sensor.desk_bulb_rssi", "-68", [
            "friendly_name": "Desk bulb RSSI", "unit_of_measurement": "dBm", "device_class": "signal_strength",
        ]),
    ].compactMap { $0 }

    /// The preview home with these registries, cut down as the frontend keeps them: without the
    /// disabled entities.
    public static let hass: HomeAssistantSnapshot = {
        var hass = DashboardPanelsPreviewFixtures.hass
        hass.states = Dictionary(
            states.map { entity in
                (entity.entityId, DashboardEntityState(
                    entityId: entity.entityId,
                    state: entity.state,
                    attributes: HADashboardValue(any: entity.attributes.dictionary).objectValue ?? [:]
                ))
            },
            uniquingKeysWith: { first, _ in first }
        )
        hass.devices = Dictionary(
            ConfigDevice.list(from: devices).map { device in
                (device.id, DashboardDevice(
                    id: device.id,
                    name: device.name,
                    nameByUser: device.nameByUser,
                    areaId: device.areaId,
                    parentDeviceId: device.parentDeviceId,
                    isService: device.isService
                ))
            },
            uniquingKeysWith: { first, _ in first }
        )
        hass.entities = Dictionary(
            ConfigEntity.list(from: entities).filter { $0.disabledBy == nil }.map { entity in
                (entity.entityId, DashboardEntityRegistryEntry(
                    entityId: entity.entityId,
                    deviceId: entity.deviceId,
                    areaId: entity.areaId,
                    platform: entity.platform,
                    entityCategory: entity.entityCategory?.rawValue,
                    isHidden: entity.isHidden,
                    labels: entity.labels,
                    name: entity.name ?? entity.originalName,
                    hasEntityName: entity.hasEntityName
                ))
            },
            uniquingKeysWith: { first, _ in first }
        )
        hass.components.formUnion(["zone", "person", "automation", "scene", "script", "tag"])
        return hass
    }()

    /// What the fixture server calls the integrations of these pages.
    public static let translations: [String: String] = DashboardPanelsPreviewFixtures.translations.merging([
        "component.met.title": "Meteorologisk institutt (Met.no)",
        "component.ipp.title": "Internet Printing Protocol (IPP)",
        "component.template.title": "Template",
        "component.google_translate.title": "Google Translate text-to-speech",
        "component.esphome.title": "ESPHome",
        "component.manual.title": "Manual Alarm Control Panel",
        "component.automation.title": "Automation",
        "component.script.title": "Script",
        "component.input_boolean.title": "Input boolean",
        "component.input_number.title": "Input number",
        "component.timer.title": "Timer",
        "component.counter.title": "Counter",
        "component.homeassistant.title": "Home Assistant Core Integration",
    ]) { first, _ in first }

    /// A context over this home, in UTC. Taps go nowhere.
    public static let context: DashboardContext = {
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: states),
            describer: DashboardPreviewFixtures.describer,
            wording: DashboardWording(
                userData: ["language": "en", "time_zone": "server"],
                translations: translations,
                timeZone: DashboardPanelsPreviewFixtures.timeZone
            )
        )
        context.connectRenderer()
        return context
    }()
}
