import Foundation
import HADashboardUIKit
import HAKit
import UIKit

/// The preview home of `DashboardPreviewFixtures`, with the entities a few features need besides
/// (a vacuum, a mower, a counter, a number, a select, a thermostat with modes, a fan with presets,
/// a player that plays, lights with colours, a humidifier, a timer, a weather entity with a
/// forecast), in UTC, for the snapshot tests.
@MainActor
enum DashboardSnapshotFixtures {
    static let extraEntities: [HAEntity] = [
        // Start, pause, stop, return home, state.
        DashboardPreviewFixtures.entity("vacuum.robot", "docked", [
            "friendly_name": "Robot vacuum",
            "supported_features": 1 | 4 | 8 | 16 | 4096 | 8192,
        ]),
        // Start mowing, pause, dock.
        DashboardPreviewFixtures.entity("lawn_mower.garden", "docked", [
            "friendly_name": "Mower",
            "supported_features": 1 | 2 | 4,
        ]),
        DashboardPreviewFixtures.entity("counter.visitors", "3", [
            "friendly_name": "Visitors",
            "minimum": 0,
            "maximum": 10,
            "step": 1,
        ]),
        DashboardPreviewFixtures.entity("number.target_humidity", "45", [
            "friendly_name": "Target humidity",
            "min": 30,
            "max": 70,
            "step": 5,
            "mode": "box",
            "unit_of_measurement": "%",
        ]),
        DashboardPreviewFixtures.entity("select.heating_mode", "comfort", [
            "friendly_name": "Heating mode",
            "options": ["eco", "comfort", "boost"],
        ]),
        DashboardPreviewFixtures.entity("climate.bedroom", "heat", [
            "friendly_name": "Bedroom thermostat",
            "current_temperature": 19,
            "temperature": 20,
            "hvac_modes": ["off", "heat", "cool", "auto"],
            "preset_modes": ["home", "away", "sleep"],
            "preset_mode": "home",
            // Target temperature, preset mode.
            "supported_features": 1 | 16,
            "min_temp": 7,
            "max_temp": 30,
        ]),
        DashboardPreviewFixtures.entity("fan.bedroom", "on", [
            "friendly_name": "Bedroom fan",
            "percentage": 66,
            "percentage_step": 33.333333333333336,
            "preset_modes": ["auto", "sleep", "nature"],
            "preset_mode": "auto",
            // Set speed, preset mode.
            "supported_features": 1 | 8,
        ]),
        DashboardPreviewFixtures.entity("media_player.living_room", "playing", [
            "friendly_name": "Living room speaker",
            "media_title": "Night Drive",
            "media_artist": "The Midnight",
            "volume_level": 0.4,
            // Pause, volume, previous, next, play.
            "supported_features": 1 | 4 | 16 | 32 | 16384,
        ]),
        // Covers, valves and actions.
        // Every position and tilt feature, three quarters open with its slats a quarter turned.
        DashboardPreviewFixtures.entity("cover.office_blinds", "open", [
            "friendly_name": "Office blinds",
            "device_class": "blind",
            "current_position": 75,
            "current_tilt_position": 25,
            "supported_features": 255,
        ]),
        // Open, close, set position.
        DashboardPreviewFixtures.entity("valve.garden", "open", [
            "friendly_name": "Garden valve",
            "current_position": 75,
            "supported_features": 1 | 2 | 4,
        ]),
        // Open the door.
        DashboardPreviewFixtures.entity("lock.back_door", "locked", [
            "friendly_name": "Back door",
            "supported_features": 1,
        ]),
        DashboardPreviewFixtures.entity("button.doorbell", "unknown", ["friendly_name": "Doorbell"]),
        // Install, backup.
        DashboardPreviewFixtures.entity("update.core", "on", [
            "friendly_name": "Home Assistant Core",
            "title": "Home Assistant Core",
            "installed_version": "2026.12.1",
            "latest_version": "2026.12.2",
            "supported_features": 1 | 8,
        ]),
        DashboardPreviewFixtures.entity("date.trip", "2026-12-24", ["friendly_name": "Trip"]),
        // Colour temperature and colours, showing a colour.
        DashboardPreviewFixtures.entity("light.desk", "on", [
            "friendly_name": "Desk lamp",
            "brightness": 200,
            "supported_color_modes": ["color_temp", "hs"],
            "color_mode": "hs",
            "hs_color": [30, 70],
            "rgb_color": [255, 166, 77],
            "min_color_temp_kelvin": 2200,
            "max_color_temp_kelvin": 6500,
        ]),
        DashboardPreviewFixtures.entity("light.reading", "on", [
            "friendly_name": "Reading light",
            "brightness": 180,
            "supported_color_modes": ["color_temp"],
            "color_mode": "color_temp",
            "color_temp_kelvin": 3500,
            "min_color_temp_kelvin": 2200,
            "max_color_temp_kelvin": 6500,
        ]),
        DashboardPreviewFixtures.entity("media_player.bedroom", "playing", [
            "friendly_name": "Bedroom speaker",
            "media_title": "Night Drive",
            "volume_level": 0.35,
            "is_volume_muted": false,
            // Volume set and mute.
            "supported_features": 4 | 8,
        ]),
        DashboardPreviewFixtures.entity("fan.desk", "on", [
            "friendly_name": "Desk fan",
            "direction": "forward",
            "oscillating": true,
            // Oscillate and direction.
            "supported_features": 2 | 4,
        ]),
        DashboardPreviewFixtures.entity("humidifier.bedroom", "on", [
            "friendly_name": "Bedroom humidifier",
            "humidity": 45,
            "min_humidity": 30,
            "max_humidity": 80,
            "device_class": "humidifier",
        ]),
        // Humidifying towards its target, from a drier room.
        DashboardPreviewFixtures.entity("humidifier.living_room", "on", [
            "friendly_name": "Living room humidifier",
            "humidity": 50,
            "current_humidity": 42,
            "action": "humidifying",
            "min_humidity": 30,
            "max_humidity": 80,
            "device_class": "humidifier",
        ]),
        DashboardPreviewFixtures.entity("calendar.family", "off", [
            "friendly_name": "Family",
            "supported_features": 7,
        ]),
        DashboardPreviewFixtures.entity("calendar.work", "on", ["friendly_name": "Work"]),
        // Create, pause, cancel, add time to and remove timers.
        DashboardPreviewFixtures.entity("timer_list.kitchen", "2", [
            "friendly_name": "Kitchen timers",
            "supported_features": 1 | 2 | 4 | 8 | 16,
        ]),
        // Add, remove, change and move items, with descriptions and due times.
        DashboardPreviewFixtures.entity("todo.shopping_list", "2", [
            "friendly_name": "Shopping list",
            "supported_features": 1 | 2 | 4 | 8 | 32 | 64,
        ]),
        DashboardPreviewFixtures.entity("timer.laundry", "paused", [
            "friendly_name": "Laundry",
            "duration": "0:30:00",
            "remaining": "0:12:00",
        ]),
        // A daily forecast.
        // What the charts are drawn from: power meters and a door.
        DashboardPreviewFixtures.entity("sensor.washer_power", "420", [
            "friendly_name": "Washer power",
            "device_class": "power",
            "state_class": "measurement",
            "unit_of_measurement": "W",
        ]),
        DashboardPreviewFixtures.entity("sensor.dryer_power", "250", [
            "friendly_name": "Dryer power",
            "device_class": "power",
            "state_class": "measurement",
            "unit_of_measurement": "W",
        ]),
        DashboardPreviewFixtures.entity("sensor.fridge_power", "90", [
            "friendly_name": "Fridge power",
            "device_class": "power",
            "state_class": "measurement",
            "unit_of_measurement": "W",
        ]),
        DashboardPreviewFixtures.entity("binary_sensor.back_door", "off", [
            "friendly_name": "Back door",
            "device_class": "door",
        ]),
        DashboardPreviewFixtures.entity("weather.forecast", "rainy", [
            "friendly_name": "Forecast",
            "temperature": 14,
            "temperature_unit": "°C",
            "precipitation_unit": "mm",
            "supported_features": 1,
        ]),
        // Armed at home or away, with a code of digits.
        DashboardPreviewFixtures.entity("alarm_control_panel.garage", "disarmed", [
            "friendly_name": "Garage alarm",
            "code_format": "number",
            "code_arm_required": true,
            "supported_features": 1 | 2,
        ]),
        DashboardPreviewFixtures.entity("camera.front_door", "idle", ["friendly_name": "Front door camera"]),
        DashboardPreviewFixtures.entity("image.doorbell", "2026-12-21T08:00:00+00:00", [
            "friendly_name": "Doorbell snapshot",
            "access_token": "token",
        ]),
        // Tones, volume and duration.
        DashboardPreviewFixtures.entity("siren.hallway", "off", [
            "friendly_name": "Hallway siren",
            "available_tones": ["fire", "doorbell"],
            "supported_features": 1 | 2 | 4 | 8 | 16,
        ]),
        DashboardPreviewFixtures.entity("event.doorbell", "2026-12-21T07:45:00.000+00:00", [
            "friendly_name": "Doorbell",
            "event_type": "pressed",
            "event_types": ["pressed"],
            "device_class": "doorbell",
        ]),
        DashboardPreviewFixtures.entity("conversation.home_assistant", "unknown", [
            "friendly_name": "Home Assistant",
        ]),
        DashboardPreviewFixtures.entity("assist_satellite.kitchen", "idle", ["friendly_name": "Kitchen satellite"]),
        DashboardPreviewFixtures.entity("calendar.family", "off", ["friendly_name": "Family"]),
    ].compactMap { $0 }

    /// The saved favourites of `light.desk`, one of each form, and the presets of `timer.laundry`:
    /// what their registry entries keep.
    static let entitySettings: [String: HADashboardValue] = [
        "light.desk": HADashboardValue(any: ["options": ["light": ["favorite_colors": [
            ["color_temp_kelvin": 2700],
            ["hs_color": [200, 80]],
            ["rgb_color": [255, 64, 64]],
            ["rgbw_color": [0, 0, 255, 100]],
            ["rgbww_color": [0, 200, 0, 60, 60]],
        ]]]]),
        "timer.laundry": HADashboardValue(any: ["options": ["timer": ["presets": [60, 300, 1800, 5400]]]]),
    ]

    /// A week of daily forecast from Monday 14 December 2026.
    static let forecast: [HADashboardValue] = [
        (22, 12, 0, 10), (17, 7, 2.5, 40), (15, 9, 12, 90), (19, 10, 0.4, 20), (21, 13, 0, 0), (16, 6, 6, 70),
        (18, 8, 1, 30),
    ].enumerated().map { day, values in
        HADashboardValue(any: [
            "datetime": "2026-12-\(14 + day)T12:00:00+00:00",
            "condition": "rainy",
            "temperature": values.0,
            "templow": values.1,
            "precipitation": values.2,
            "precipitation_probability": values.3,
        ])
    }

    /// What the cards that show a day count as now: Wednesday 16 December 2026, noon UTC.
    static let now = Date(timeIntervalSince1970: 1_797_422_400)

    /// The items of `todo.shopping_list`: two to do, one late, one with no status the app knows and
    /// one done.
    static let todoItems: [HADashboardValue] = {
        let formatter = ISO8601DateFormatter()
        return [
            HADashboardValue(any: [
                "uid": "milk",
                "summary": "Milk",
                "status": "needs_action",
                "due": formatter.string(from: now.addingTimeInterval(2 * 86400 + 3600)),
            ]),
            HADashboardValue(any: [
                "uid": "filter",
                "summary": "Change the water filter",
                "status": "needs_action",
                "description": "Under the sink",
                "due": formatter.string(from: now.addingTimeInterval(-3 * 3600 - 60)),
            ]),
            HADashboardValue(any: ["uid": "bread", "summary": "Bread", "status": "waiting"]),
            HADashboardValue(any: ["uid": "eggs", "summary": "Eggs", "status": "completed"]),
        ]
    }()

    /// The timers of `timer_list.kitchen` at `now`: one finished a minute ago, one running with
    /// a name, one paused with none, one cancelled, which is not shown.
    static let timerListTimers: [HADashboardValue] = [
        HADashboardValue(any: [
            "timer_id": "eggs", "name": "Eggs", "status": "finished", "created_duration": 420,
            "total_duration": 420, "ended_at": "2026-12-16T11:59:00+00:00",
        ]),
        HADashboardValue(any: [
            "timer_id": "pasta", "name": "Pasta", "status": "active", "created_duration": 600,
            "total_duration": 660, "finishes_at": "2026-12-16T12:09:53+00:00",
        ]),
        HADashboardValue(any: [
            "timer_id": "bread", "status": "paused", "created_duration": 5400,
            "total_duration": 5400, "paused_remaining": 3725,
        ]),
        HADashboardValue(any: [
            "timer_id": "tea", "name": "Tea", "status": "cancelled", "created_duration": 240,
            "total_duration": 240, "ended_at": "2026-12-16T11:58:00+00:00",
        ]),
    ]

    /// The events of the calendar cards' week, around `now`: a day out, an appointment that has
    /// been, a match to come, a holiday across the weekend.
    static let calendarEvents: [String: [HADashboardValue]] = [
        "calendar.family": [
            HADashboardValue(any: ["uid": "bins", "summary": "Bins out", "start": "2026-12-16", "end": "2026-12-17"]),
            HADashboardValue(any: [
                "uid": "dentist",
                "summary": "Dentist",
                "start": "2026-12-16T09:00:00+00:00",
                "end": "2026-12-16T10:00:00+00:00",
            ]),
            HADashboardValue(any: [
                "uid": "football",
                "summary": "Football",
                "start": "2026-12-18T18:00:00+00:00",
                "end": "2026-12-18T20:00:00+00:00",
            ]),
        ],
        "calendar.work": [
            HADashboardValue(any: ["uid": "holiday", "summary": "Holiday", "start": "2026-12-19", "end": "2026-12-23"]),
            HADashboardValue(any: [
                "uid": "standup",
                "summary": "Stand-up",
                "start": "2026-12-16T13:30:00+00:00",
                "end": "2026-12-16T13:45:00+00:00",
            ]),
        ],
    ]

    /// Every entity, changed two hours before the tests run: the details say how long ago an
    /// entity changed, which for a fixed date would read differently each month.
    static let entities: [HAEntity] = {
        let changed = Date().addingTimeInterval(-2 * 3600)
        return (DashboardPreviewFixtures.entities + extraEntities).compactMap { entity in
            try? HAEntity(
                entityId: entity.entityId,
                state: entity.state,
                lastChanged: changed,
                lastUpdated: changed,
                attributes: entity.attributes.dictionary,
                context: .init(id: entity.entityId, userId: nil, parentId: nil)
            )
        }
    }()

    static let hass: HomeAssistantSnapshot = {
        var hass = DashboardPreviewFixtures.hass
        for entity in extraEntities {
            hass.states[entity.entityId] = DashboardEntityState(
                entityId: entity.entityId,
                state: entity.state,
                attributes: HADashboardValue(any: entity.attributes.dictionary).objectValue ?? [:]
            )
        }
        hass.entities["climate.bedroom"] = DashboardEntityRegistryEntry(entityId: "climate.bedroom", areaId: "bedroom")
        hass.entities["fan.bedroom"] = DashboardEntityRegistryEntry(entityId: "fan.bedroom", areaId: "bedroom")
        // Hidden, so the updates card keeps counting the two it was drawn with.
        hass.entities["update.core"] = DashboardEntityRegistryEntry(entityId: "update.core", isHidden: true)
        // Hidden, so the summary cards keep saying what they were drawn with.
        hass.entities["alarm_control_panel.garage"] = DashboardEntityRegistryEntry(
            entityId: "alarm_control_panel.garage",
            isHidden: true
        )
        return hass
    }()

    /// What the logbook cards list at `now`: a door today and yesterday, and a switch turned on by
    /// an automation.
    static let logbook: [HADashboardValue] = [
        [
            "when": .number(now.timeIntervalSince1970 - 600), "entity_id": "binary_sensor.back_door", "state": "off",
        ],
        [
            "when": .number(now.timeIntervalSince1970 - 900), "entity_id": "binary_sensor.back_door", "state": "on",
        ],
        [
            "when": .number(now.timeIntervalSince1970 - 7200), "entity_id": "switch.coffee_machine", "state": "on",
            "context_domain": "automation", "context_name": "Morning coffee",
            "context_event_type": "automation_triggered",
        ],
        [
            "when": .number(now.timeIntervalSince1970 - 50000), "entity_id": "binary_sensor.back_door",
            "state": "unavailable",
        ],
    ]

    /// The entities whose past the charts read. Only theirs: the details of the others are drawn
    /// as they were, without a history.
    static let chartEntityIds: Set<String> = [
        "sensor.washer_power", "sensor.dryer_power", "sensor.fridge_power", "binary_sensor.back_door",
    ]

    /// A context over the home, in UTC, with one repair and two updates waiting. Taps go nowhere.
    static let context: DashboardContext = {
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: entities),
            describer: DashboardPreviewFixtures.describer,
            wording: DashboardWording(userData: ["language": "en", "time_zone": "server"], timeZone: "UTC")
        )
        context.connectRenderer()
        context.repairsCount = 1
        context.discoveredDevicesCount = 2
        context.loadEntitySettings = { entitySettings[$0] }
        // A camera's still and an image entity's picture: a picture of a sunset.
        context.loadImageData = { source in
            switch source {
            case .camera(entityId: "camera.front_door"):
                picture(size: CGSize(width: 640, height: 360))
            case let .serverPath(path) where path.hasPrefix("/api/image_proxy/image.doorbell"):
                picture(size: CGSize(width: 480, height: 480))
            default:
                nil
            }
        }
        context.todoItems = { entityId in
            AsyncStream { continuation in
                if entityId == "todo.shopping_list" {
                    continuation.yield(todoItems)
                }
                continuation.finish()
            }
        }
        // The cards' hours only: the details, which ask for another range, are drawn without any.
        context.loadLogbook = { entityIds, hours in
            guard hours == HADashboardLogbookCard(value: .object([:])).hoursToShow else {
                return []
            }
            return logbook.filter { entityIds.contains($0["entity_id"]?.stringValue ?? "") }
        }
        context.loadStateHistory = { entityId, hours in
            guard chartEntityIds.contains(entityId), let entity = context.states.entity(entityId) else {
                return []
            }
            return DashboardPreviewFixtures.stateHistory(of: entity, hours: hours, until: now)
        }
        context.loadStatisticsDuringPeriod = { request in
            request.statisticIds.reduce(into: [:]) { loaded, statisticId in
                if chartEntityIds.contains(statisticId), let entity = context.states.entity(statisticId) {
                    loaded[statisticId] = DashboardPreviewFixtures.statistics(of: entity, request: request, until: now)
                }
            }
        }
        context.loadStatisticDuringPeriod = { request in
            guard chartEntityIds.contains(request.statisticId),
                  let entity = context.states.entity(request.statisticId) else {
                return nil
            }
            return DashboardPreviewFixtures.statistic(of: entity, until: now)
        }
        // A calendar's events: the details' next days from today, whose titles do not change with
        // the day the tests run, and the calendar cards' week around `now` for any other range.
        context.calendarEvents = { entityId, start, _ in
            AsyncStream { continuation in
                if abs(start.timeIntervalSinceNow) < 86400, entityId == "calendar.family" {
                    continuation.yield(familyEvents(from: start))
                } else {
                    continuation.yield(calendarEvents[entityId] ?? [])
                }
                continuation.finish()
            }
        }
        context.timerListTimers = { entityId in
            AsyncStream { continuation in
                if entityId == "timer_list.kitchen" {
                    continuation.yield(timerListTimers)
                }
                continuation.finish()
            }
        }
        context.forecasts = { entityId, type in
            AsyncStream { continuation in
                if entityId == "weather.forecast", type == "daily" {
                    continuation.yield(forecast)
                }
                continuation.finish()
            }
        }
        return context
    }()

    /// A picture of a sunset, drawn rather than read from a file: a sky going from orange to
    /// purple over a dark ground, with the sun on the horizon.
    static func picture(size: CGSize) -> Data? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let colors = [UIColor.systemOrange.cgColor, UIColor.systemPurple.cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: nil) {
                context.cgContext.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: 0, y: size.height * 0.7),
                    end: .zero,
                    options: []
                )
            }
            UIColor.systemYellow.setFill()
            let sun = size.height * 0.2
            context.cgContext.fillEllipse(in: CGRect(
                x: size.width / 2 - sun / 2,
                y: size.height * 0.7 - sun / 2,
                width: sun,
                height: sun
            ))
            UIColor.black.withAlphaComponent(0.8).setFill()
            context.fill(CGRect(x: 0, y: size.height * 0.7, width: size.width, height: size.height * 0.3))
        }
        .pngData()
    }

    /// Three events of the family's calendar, from the day `start` is in.
    static func familyEvents(from start: Date) -> [HADashboardValue] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        let today = calendar.startOfDay(for: start)
        let formatter = ISO8601DateFormatter()
        let day = DateFormatter()
        day.calendar = calendar
        day.timeZone = calendar.timeZone
        day.dateFormat = "yyyy-MM-dd"
        func at(_ days: Int, _ hours: Int) -> String {
            formatter.string(from: today.addingTimeInterval(TimeInterval(days * 86400 + hours * 3600)))
        }
        func date(_ days: Int) -> String {
            day.string(from: today.addingTimeInterval(TimeInterval(days * 86400)))
        }
        return [
            HADashboardValue(any: ["summary": "Football practice", "start": at(0, 18), "end": at(0, 19)]),
            HADashboardValue(any: ["summary": "Bins out", "start": date(1), "end": date(2)]),
            HADashboardValue(any: ["summary": "Dentist", "start": at(1, 9), "end": at(1, 10)]),
        ]
    }
}
