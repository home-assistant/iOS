import HADashboardKit
import HADashboardStrategies

/// A home to generate dashboards from: three floors (the basement has no areas), five areas (the
/// garage on no floor, the attic empty), devices in areas, a device in an area through its parent,
/// devices in none, entities without a device or without a registry entry, a hidden entity, a
/// light group and the entities a server always has.
///
/// Its states are listed in the order the server holds them.
enum FixtureHome {
    static var snapshot: HomeAssistantSnapshot {
        HomeAssistantSnapshot(
            states: states,
            entityOrder: states.map(\.entityId),
            entities: entities,
            devices: devices,
            areas: areas,
            floors: floors,
            panels: ["home", "light", "climate", "security", "maintenance", "energy"],
            components: ["logbook"],
            user: DashboardUser(id: "bruno", name: "Bruno", isAdmin: true),
            energyPreferences: DashboardEnergyPreferences(hasGridConsumption: true)
        )
    }

    /// The same home with the usage prediction integration loaded and predicting.
    static var withPredictions: HomeAssistantSnapshot {
        var hass = snapshot
        hass.components.insert("usage_prediction")
        hass.predictedCommonControls = [
            "light.kitchen", "camera.driveway", "light.bedroom_hidden", "switch.coffee_machine", "sensor.gone",
        ]
        return hass
    }

    /// A server with nothing set up: no areas, no devices, only the home zone.
    static var empty: HomeAssistantSnapshot {
        HomeAssistantSnapshot(
            states: [DashboardEntityState(entityId: "zone.home", state: "0")],
            entities: [DashboardEntityRegistryEntry(entityId: "zone.home", platform: "zone")],
            panels: ["home", "light", "climate", "security", "maintenance", "energy"],
            user: DashboardUser(id: "bruno", name: "Bruno", isAdmin: true)
        )
    }

    static let floors = [
        DashboardFloor(floorId: "ground", name: "Ground floor", level: 0),
        DashboardFloor(floorId: "upstairs", name: "Upstairs", level: 1),
        DashboardFloor(floorId: "basement", name: "Basement", icon: "mdi:stairs-down", level: -1),
    ]

    static let areas = [
        DashboardArea(
            areaId: "living_room",
            name: "Living room",
            icon: "mdi:sofa",
            floorId: "ground",
            temperatureEntityId: "sensor.living_room_temperature",
            humidityEntityId: "sensor.living_room_humidity"
        ),
        DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground"),
        DashboardArea(areaId: "bedroom", name: "Bedroom", floorId: "upstairs"),
        DashboardArea(areaId: "garage", name: "Garage"),
        DashboardArea(areaId: "attic", name: "Attic", icon: "mdi:home-roof", floorId: "upstairs"),
    ]

    static let devices = [
        DashboardDevice(id: "dev_ceiling", name: "Ceiling light", areaId: "living_room"),
        DashboardDevice(id: "dev_thermostat", name: "Thermostat", areaId: "living_room"),
        DashboardDevice(id: "dev_climate_sensor", name: "Climate sensor", areaId: "living_room"),
        DashboardDevice(id: "dev_tv", name: "TV", nameByUser: "Living room TV", areaId: "living_room"),
        // In the living room through the ceiling light it is paired with.
        DashboardDevice(id: "dev_remote", name: "Remote", parentDeviceId: "dev_ceiling"),
        DashboardDevice(id: "dev_coffee", name: "Coffee machine", areaId: "kitchen"),
        DashboardDevice(id: "dev_kitchen_window", name: "Window sensor", areaId: "kitchen"),
        DashboardDevice(id: "dev_speaker", name: "Sonos One", nameByUser: "Kitchen speaker", areaId: "kitchen"),
        DashboardDevice(id: "dev_dishwasher", name: "Dishwasher", areaId: "kitchen"),
        DashboardDevice(id: "dev_bedroom_lamp", name: "Bedroom lamp", areaId: "bedroom"),
        DashboardDevice(id: "dev_blind", name: "Blind", areaId: "bedroom"),
        DashboardDevice(id: "dev_garage_door", name: "Garage door", areaId: "garage"),
        DashboardDevice(id: "dev_camera", name: "Driveway camera", areaId: "garage"),
        DashboardDevice(id: "dev_printer", name: "Printer"),
        DashboardDevice(id: "dev_phone", name: "Pixel", nameByUser: "Bruno's phone"),
    ]

    static let states = [
        state("light.living_room_ceiling", "on", ["supported_color_modes": ["brightness"]]),
        state("light.living_room_lamp", "off", ["supported_color_modes": ["onoff"]]),
        state("climate.thermostat", "heat", ["supported_features": 1]),
        state("sensor.living_room_temperature", "21.5", ["device_class": "temperature"]),
        state("sensor.living_room_humidity", "45", ["device_class": "humidity"]),
        state("media_player.living_room_tv", "playing"),
        state("scene.movie_night", "2026-12-01T20:00:00+00:00"),
        state("automation.lights_at_sunset", "on"),
        state("sensor.remote_battery", "15", ["device_class": "battery"]),
        state("binary_sensor.remote_charging", "on", ["device_class": "battery_charging"]),
        state("light.kitchen", "on", ["supported_color_modes": ["color_temp"]]),
        state("switch.coffee_machine", "off"),
        state("sensor.coffee_machine_battery", "80", ["device_class": "battery"]),
        state("sensor.coffee_machine_firmware", "1.2"),
        state("binary_sensor.kitchen_window", "off", ["device_class": "window"]),
        state("media_player.kitchen_speaker", "idle"),
        state("binary_sensor.dishwasher_problem", "on", ["device_class": "problem"]),
        state("light.bedroom_lamp", "off", ["supported_color_modes": ["hs"]]),
        state("cover.bedroom_blind", "open", ["device_class": "blind", "supported_features": 3]),
        state("light.bedroom_hidden", "off"),
        state("cover.garage_door", "closed", ["device_class": "garage", "supported_features": 3]),
        state("camera.driveway", "idle"),
        state("lock.garage", "locked"),
        state("light.porch", "off", ["supported_color_modes": ["brightness"]]),
        state("alarm_control_panel.home", "disarmed"),
        state("binary_sensor.hallway_smoke", "off", ["device_class": "smoke"]),
        state("sensor.printer_ink", "40"),
        state("sensor.printer_status", "idle"),
        state("sensor.phone_battery", "10", ["device_class": "battery"]),
        state("weather.home", "sunny"),
        state("weather.backyard", "rainy"),
        state("person.bruno", "home"),
        state("zone.home", "1"),
        state("light.downstairs", "on", [
            "entity_id": ["light.living_room_ceiling", "light.kitchen"],
            "supported_color_modes": ["brightness"],
        ]),
    ]

    /// `light.porch` has no registry entry, so it has no area and no device.
    static let entities = [
        entry("light.living_room_ceiling", device: "dev_ceiling", platform: "hue"),
        entry("light.living_room_lamp", area: "living_room", platform: "tplink"),
        entry("climate.thermostat", device: "dev_thermostat", platform: "nest"),
        entry("sensor.living_room_temperature", device: "dev_climate_sensor", platform: "zha"),
        entry("sensor.living_room_humidity", device: "dev_climate_sensor", platform: "zha"),
        entry("media_player.living_room_tv", device: "dev_tv", platform: "cast"),
        entry("scene.movie_night", area: "living_room", platform: "homeassistant"),
        entry("automation.lights_at_sunset", area: "living_room", platform: "automation"),
        entry("sensor.remote_battery", device: "dev_remote", platform: "zha"),
        entry("binary_sensor.remote_charging", device: "dev_remote", platform: "zha"),
        entry("light.kitchen", area: "kitchen", platform: "hue"),
        entry("switch.coffee_machine", device: "dev_coffee", platform: "tuya"),
        entry("sensor.coffee_machine_battery", device: "dev_coffee", platform: "tuya"),
        entry("sensor.coffee_machine_firmware", device: "dev_coffee", platform: "tuya", category: "config"),
        entry("binary_sensor.kitchen_window", device: "dev_kitchen_window", platform: "zha"),
        entry("media_player.kitchen_speaker", device: "dev_speaker", platform: "sonos"),
        entry("binary_sensor.dishwasher_problem", device: "dev_dishwasher", platform: "home_connect"),
        entry("light.bedroom_lamp", device: "dev_bedroom_lamp", platform: "hue"),
        entry("cover.bedroom_blind", device: "dev_blind", platform: "somfy"),
        entry("light.bedroom_hidden", area: "bedroom", platform: "hue", isHidden: true),
        entry("cover.garage_door", device: "dev_garage_door", platform: "ratgdo"),
        entry("camera.driveway", device: "dev_camera", platform: "unifiprotect"),
        entry("lock.garage", area: "garage", platform: "nuki"),
        entry("alarm_control_panel.home", platform: "manual"),
        entry("binary_sensor.hallway_smoke", platform: "zha"),
        entry("sensor.printer_ink", device: "dev_printer", platform: "ipp"),
        entry("sensor.printer_status", device: "dev_printer", platform: "ipp", category: "diagnostic"),
        entry("sensor.phone_battery", device: "dev_phone", platform: "mobile_app"),
        entry("weather.home", platform: "met"),
        entry("weather.backyard", platform: "met"),
        entry("person.bruno", platform: "person"),
        entry("zone.home", platform: "zone"),
        entry("light.downstairs", platform: "group"),
    ]

    static func state(
        _ entityId: String,
        _ state: String,
        _ attributes: [String: HADashboardValue] = [:]
    ) -> DashboardEntityState {
        DashboardEntityState(entityId: entityId, state: state, attributes: attributes)
    }

    static func entry(
        _ entityId: String,
        device: String? = nil,
        area: String? = nil,
        platform: String,
        category: String? = nil,
        isHidden: Bool = false
    ) -> DashboardEntityRegistryEntry {
        DashboardEntityRegistryEntry(
            entityId: entityId,
            deviceId: device,
            areaId: area,
            platform: platform,
            entityCategory: category,
            isHidden: isHidden
        )
    }
}
