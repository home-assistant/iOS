import HADashboardUIKit
import HAKit
import SwiftUI

/// What ``DashboardPanelsPreviewHost`` answers with: the preview home of
/// `DashboardPreviewFixtures` with to-do lists, a calendar, updates and a person added, in UTC, and
/// the history, activity, energy statistics, repairs and discovered devices the pages read.
///
/// Every answer is worked out from what is asked (the stretch, the entities), never from the
/// clock, so a page pointed at a fixed stretch draws the same each time. The calendar's events are
/// the one exception: they are put on today, for the demo's month to have something in it.
@MainActor
public enum DashboardPanelsPreviewFixtures {
    /// The time zone the fixture server is in, so the pages write the same times on every machine.
    public static let timeZone = "UTC"

    /// A stretch of a morning, to point the history and activity pages at: 1 June 2026, 08:00 to
    /// 14:00 UTC.
    public static let morning = DateInterval(
        start: Date(timeIntervalSince1970: 1_780_300_800),
        duration: 6 * 3600
    )

    /// The history page's address for `morning`, on the lights, the temperature and the coffee
    /// machine.
    public static let historyAddress =
        "/history?entity_id=light.ceiling,light.floor_lamp,sensor.living_room_temperature,"
            + "sensor.living_room_humidity,switch.coffee_machine"
            + "&start_date=2026-06-01T08:00:00.000Z&end_date=2026-06-01T14:00:00.000Z"

    /// The activity page's address for `morning`, on everything.
    public static let logbookAddress = "/logbook?start_date=2026-06-01T08:00:00.000Z&end_date=2026-06-01T14:00:00.000Z"

    /// The to-do page's address on the shopping list.
    public static let todoAddress = "/todo?entity_id=todo.shopping"

    /// To-do lists, a calendar, updates, and a person, besides the preview home's entities.
    public static let entities: [HAEntity] = DashboardPreviewFixtures.entities + [
        // Create, delete, update, move, due date, description.
        DashboardPreviewFixtures.entity("todo.shopping", "3", [
            "friendly_name": "Shopping list",
            "supported_features": 1 | 2 | 4 | 8 | 16 | 64,
        ]),
        DashboardPreviewFixtures.entity(
            "todo.chores",
            "1",
            ["friendly_name": "Chores", "supported_features": 1 | 2 | 4]
        ),
        DashboardPreviewFixtures.entity("calendar.family", "off", ["friendly_name": "Family", "supported_features": 7]),
        DashboardPreviewFixtures.entity("update.home_assistant_core_update", "on", [
            "friendly_name": "Home Assistant Core Update",
            "title": "Home Assistant Core",
            "installed_version": "2026.12.0",
            "latest_version": "2026.12.1",
            // Install, progress, release notes.
            "supported_features": 1 | 4 | 16,
        ]),
        DashboardPreviewFixtures.entity("update.desk_bulb_firmware", "on", [
            "friendly_name": "Desk bulb Firmware",
            "title": "Firmware",
            "installed_version": "1.2.0",
            "latest_version": "1.3.1",
            "supported_features": 1 | 4,
        ]),
        DashboardPreviewFixtures.entity("update.mosquitto_broker_update", "on", [
            "friendly_name": "Mosquitto broker Update",
            "title": "Mosquitto broker",
            "installed_version": "6.4.0",
            "latest_version": "6.5.0",
            "supported_features": 1 | 4 | 16,
        ]),
        DashboardPreviewFixtures.entity("person.bruno", "home", [
            "friendly_name": "Bruno",
            "latitude": 52.3731,
            "longitude": 4.8922,
            "gps_accuracy": 20,
        ]),
    ].compactMap { $0 }

    public static let hass: HomeAssistantSnapshot = {
        var hass = DashboardPreviewFixtures.hass
        hass.states = Dictionary(
            entities.map { entity in
                (entity.entityId, DashboardEntityState(
                    entityId: entity.entityId,
                    state: entity.state,
                    attributes: HADashboardValue(any: entity.attributes.dictionary).objectValue ?? [:]
                ))
            },
            uniquingKeysWith: { first, _ in first }
        )
        for entry in [
            DashboardEntityRegistryEntry(entityId: "update.home_assistant_core_update", platform: "hassio"),
            DashboardEntityRegistryEntry(entityId: "update.mosquitto_broker_update", platform: "hassio"),
            DashboardEntityRegistryEntry(
                entityId: "update.desk_bulb_firmware",
                deviceId: "desk_bulb",
                platform: "zha",
                name: "Firmware",
                hasEntityName: true
            ),
        ] {
            hass.entities[entry.entityId] = entry
        }
        hass.devices["desk_bulb"] = DashboardDevice(id: "desk_bulb", name: "Desk bulb", areaId: "bedroom")
        hass.panels.formUnion(["todo", "calendar", "energy", "history", "logbook", "map"])
        return hass
    }()

    /// What the fixture server calls its integrations.
    public static let translations: [String: String] = [
        "component.hassio.title": "Home Assistant Supervisor",
        "component.hue.title": "Philips Hue",
        "component.zha.title": "Zigbee Home Automation",
        "component.cast.title": "Google Cast",
        "component.shelly.title": "Shelly",
        "component.demo.title": "Demo",
    ]

    /// A context over the fixture home, in UTC, whose to-do lists and calendar read the items and
    /// events below. Taps go nowhere.
    public static let context: DashboardContext = {
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: entities),
            describer: DashboardPreviewFixtures.describer,
            // Times in the server's zone rather than the device's, as the frontend's profile allows.
            wording: DashboardWording(
                userData: ["language": "en", "time_zone": "server"],
                translations: translations,
                timeZone: timeZone
            )
        )
        context.connectRenderer()
        context.todoItems = { entityId in
            let items = todoItems[entityId] ?? []
            return AsyncStream { continuation in
                continuation.yield(items)
                continuation.finish()
            }
        }
        context.calendarEvents = { entityId, start, end in
            let events = entityId == "calendar.family" ? calendarEvents(from: start, to: end) : []
            return AsyncStream { continuation in
                continuation.yield(events)
                continuation.finish()
            }
        }
        context.repairsCount = repairs.issues(showingIgnored: false).count
        context.discoveredDevicesCount = discoveredFlows.count
        return context
    }()

    // MARK: - To-do lists and calendar

    /// The items of each to-do list, as the server sends them.
    public static let todoItems: [String: [HADashboardValue]] = [
        "todo.shopping": [
            ["uid": "milk", "summary": "Milk", "status": "needs_action"],
            [
                "uid": "coffee",
                "summary": "Coffee beans",
                "status": "needs_action",
                "description": "Whole beans, medium roast",
                "due": "2026-06-01",
            ],
            ["uid": "bread", "summary": "Sourdough bread", "status": "needs_action", "description": "From the bakery"],
            ["uid": "batteries", "summary": "AA batteries", "status": "needs_action", "due": "2036-01-15T18:00:00Z"],
            ["uid": "apples", "summary": "Apples", "status": "completed"],
            ["uid": "eggs", "summary": "Eggs", "status": "completed", "due": "2026-05-20"],
        ],
        "todo.chores": [
            ["uid": "plants", "summary": "Water the plants", "status": "needs_action"],
            ["uid": "bins", "summary": "Take the bins out", "status": "completed"],
        ],
    ]

    /// The family calendar's events over a stretch: two on the day the stretch holds today, or on
    /// its middle day when it does not.
    private static func calendarEvents(from start: Date, to end: Date) -> [HADashboardValue] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZone) ?? .gmt
        let now = Date()
        let day = calendar
            .startOfDay(for: start ... end ~= now ? now : start.addingTimeInterval(end.timeIntervalSince(start) / 2))
        let formatter = ISO8601DateFormatter()
        func at(_ hours: Double) -> HADashboardValue {
            ["dateTime": .string(formatter.string(from: day.addingTimeInterval(hours * 3600)))]
        }
        let dayFormatter = DateFormatter()
        dayFormatter.calendar = calendar
        dayFormatter.timeZone = calendar.timeZone
        dayFormatter.dateFormat = "yyyy-MM-dd"
        return [
            [
                "uid": "swim",
                "summary": "Swimming lesson",
                "start": at(9),
                "end": at(10),
                "location": "Sports centre",
                "rrule": "FREQ=WEEKLY",
            ],
            [
                "uid": "dinner",
                "summary": "Dinner with friends",
                "start": at(19),
                "end": at(21.5),
                "description": "Bring dessert",
            ],
            [
                "uid": "holiday",
                "summary": "Bank holiday",
                "start": .string(dayFormatter.string(from: day)),
                "end": .string(dayFormatter.string(from: day.addingTimeInterval(86400))),
            ],
        ]
    }

    // MARK: - History and activity

    /// The states an entity went through over a stretch: a numeric sensor drifting around its
    /// state, anything else switching between on and off.
    public static func history(of entityId: String, in interval: DateInterval) -> [DashboardHistoryPoint] {
        let steps = 12
        let step = interval.duration / Double(steps)
        guard let entity = entities.first(where: { $0.entityId == entityId }) else {
            return []
        }
        if let value = Double(entity.state) {
            let drift = [0, 0.4, 0.9, 1.1, 0.8, 0.2, -0.3, -0.6, -0.4, 0.1, 0.5, 0.3]
            return (0 ..< steps).map { index in
                DashboardHistoryPoint(
                    date: interval.start.addingTimeInterval(Double(index) * step),
                    state: String(format: "%.1f", value + drift[index] * max(1, value / 20))
                )
            }
        }
        let switches = [0, 3, 4, 7, 10]
        return switches.enumerated().map { index, part in
            DashboardHistoryPoint(
                date: interval.start.addingTimeInterval(Double(part) * step),
                state: index.isMultiple(of: 2) ? "off" : "on"
            )
        }
    }

    /// What happened over a stretch, newest first: to the entities asked for, or to the lights,
    /// the lock and the coffee machine when none are.
    public static func logbook(of entityIds: [String], in interval: DateInterval) -> [HADashboardValue] {
        let events: [(offset: Double, entityId: String, state: String)] = [
            (0.5, "light.ceiling", "on"),
            (0.75, "switch.coffee_machine", "on"),
            (1.25, "lock.front_door", "unlocked"),
            (1.3, "lock.front_door", "locked"),
            (2, "switch.coffee_machine", "off"),
            (3.5, "light.ceiling", "off"),
            (4, "cover.blinds", "open"),
            (5, "light.floor_lamp", "on"),
        ]
        let hours = interval.duration / 3600 / 6
        return events
            .filter { entityIds.isEmpty || entityIds.contains($0.entityId) }
            .map { event -> HADashboardValue in
                [
                    "when": .number(interval.start.timeIntervalSince1970 + event.offset * hours * 3600),
                    "entity_id": .string(event.entityId),
                    "state": .string(event.state),
                ]
            }
            .reversed()
    }

    // MARK: - Energy

    /// A grid with a price, solar panels, a battery, gas and water, and two devices.
    public static let energyPreferences = EnergyDashboardPreferences(
        sources: [
            .grid(EnergyGridSource(
                importStatistic: "sensor.grid_import",
                exportStatistic: "sensor.grid_export",
                costStatistic: "sensor.grid_import_cost"
            )),
            .solar(EnergySolarSource(statistic: "sensor.solar_production")),
            .battery(EnergyBatterySource(
                chargeStatistic: "sensor.battery_charge",
                dischargeStatistic: "sensor.battery_discharge"
            )),
            .gas(EnergyResourceSource(statistic: "sensor.gas_meter", unitOfMeasurement: "m³")),
            .water(EnergyResourceSource(statistic: "sensor.water_meter", unitOfMeasurement: "L")),
        ],
        devices: [
            EnergyDashboardPreferences.Device(statistic: "sensor.washing_machine_energy"),
            EnergyDashboardPreferences.Device(statistic: "sensor.dishwasher_energy"),
        ]
    )

    /// The names and units the recorder keeps for the energy statistics.
    public static let energyMetadata: [String: (name: String?, unit: String?)] = [
        "sensor.grid_import": ("Grid import", "kWh"),
        "sensor.grid_export": ("Grid export", "kWh"),
        "sensor.grid_import_cost": ("Grid import cost", "EUR"),
        "sensor.solar_production": ("Solar production", "kWh"),
        "sensor.battery_charge": ("Battery charge", "kWh"),
        "sensor.battery_discharge": ("Battery discharge", "kWh"),
        "sensor.gas_meter": ("Gas meter", "m³"),
        "sensor.water_meter": ("Water meter", "L"),
        "sensor.washing_machine_energy": ("Washing machine", "kWh"),
        "sensor.dishwasher_energy": ("Dishwasher", "kWh"),
    ]

    /// The change of each statistic in each part of a stretch: a sunny day's shape, repeated.
    public static func energyChanges(
        of statisticIds: [String],
        from start: Date,
        to end: Date,
        step: Calendar.Component
    ) -> EnergyChanges {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZone) ?? .gmt
        var starts: [Date] = []
        var date = start
        while date < end, starts.count < 400 {
            starts.append(date)
            guard let next = calendar.date(byAdding: step, value: 1, to: date) else {
                break
            }
            date = next
        }
        // Per part of the day, by the hour of the part's start.
        let sun = [0, 0, 0, 0, 0, 0, 0.1, 0.4, 0.9, 1.5, 2.0, 2.4, 2.5, 2.3, 1.9, 1.3, 0.7, 0.2, 0, 0, 0, 0, 0, 0]
        let use = [
            0.3,
            0.2,
            0.2,
            0.2,
            0.2,
            0.3,
            0.6,
            0.9,
            0.7,
            0.5,
            0.5,
            0.6,
            0.8,
            0.6,
            0.5,
            0.6,
            0.9,
            1.4,
            1.8,
            1.5,
            1.1,
            0.8,
            0.5,
            0.4,
        ]
        let scale: Double = switch step {
        case .day: 24
        case .month: 720
        case .minute: 1.0 / 12
        default: 1
        }
        func values(_ statistic: String, hour: Int) -> Double {
            let solar = sun[hour]
            let home = use[hour]
            let fromBattery = solar == 0 ? min(home, 0.3) : 0
            let toBattery = solar > home ? min(solar - home, 0.5) : 0
            let gridIn = max(0, home - solar - fromBattery)
            let gridOut = max(0, solar - home - toBattery)
            return switch statistic {
            case "sensor.grid_import": gridIn
            case "sensor.grid_export": gridOut
            case "sensor.grid_import_cost": gridIn * 0.3
            case "sensor.solar_production": solar
            case "sensor.battery_charge": toBattery
            case "sensor.battery_discharge": fromBattery
            case "sensor.gas_meter": hour < 7 || hour > 20 ? 0.12 : 0.04
            case "sensor.water_meter": [7, 8, 19, 20].contains(hour) ? 24 : 3
            case "sensor.washing_machine_energy": (9 ... 11).contains(hour) ? 0.4 : 0
            case "sensor.dishwasher_energy": (20 ... 21).contains(hour) ? 0.6 : 0
            default: 0
            }
        }
        return EnergyChanges(byStatistic: Dictionary(uniqueKeysWithValues: statisticIds.map { statistic in
            (statistic, starts.map { start in
                let hour = step == .hour || step == .minute ? calendar.component(.hour, from: start) : 12
                let value = (values(statistic, hour: hour) * scale * 1000).rounded() / 1000
                return EnergyChanges.Change(start: start, value: value)
            })
        }))
    }

    // MARK: - Settings

    /// Three issues: one that can be repaired, one that breaks in a coming version, and one the
    /// user ignored.
    public static let repairs = RepairsPage(
        issues: [
            RepairsIssue(
                domain: "demo",
                issueId: "transmogrifier_deprecated",
                isFixable: true,
                severity: .warning,
                learnMoreURL: URL(string: "https://www.home-assistant.io/"),
                translationKey: "transmogrifier_deprecated"
            ),
            RepairsIssue(
                domain: "hue",
                issueId: "bridge_firmware",
                severity: .error,
                breaksInVersion: "2027.2.0",
                translationKey: "bridge_firmware",
                translationPlaceholders: ["name": "Hue Bridge"]
            ),
            RepairsIssue(
                domain: "zha",
                issueId: "old_coordinator",
                severity: .critical,
                isIgnored: true,
                dismissedVersion: "2026.11.0",
                translationKey: "old_coordinator"
            ),
        ],
        translations: [
            "component.demo.issues.transmogrifier_deprecated.title": "The transmogrifier is deprecated",
            "component.demo.issues.transmogrifier_deprecated.description":
                "The transmogrifier component is deprecated and will be removed.",
            "component.hue.issues.bridge_firmware.title": "{name} needs a firmware update",
            "component.hue.issues.bridge_firmware.description": "Update **{name}** in the Hue app.",
            "component.zha.issues.old_coordinator.title": "The Zigbee coordinator is out of date",
        ]
    )

    /// Three devices the integrations discovered on the network.
    public static let discoveredFlows: [DiscoveredFlow] = [
        DiscoveredFlow(
            flowId: "hue-1",
            handler: "hue",
            source: .zeroconf,
            uniqueId: "001788fffe",
            titlePlaceholders: ["name": "Hue Bridge"],
            configurationURL: URL(string: "http://192.0.2.10")
        ),
        DiscoveredFlow(
            flowId: "cast-1",
            handler: "cast",
            source: .zeroconf,
            titlePlaceholders: ["name": "Living room TV"]
        ),
        DiscoveredFlow(flowId: "shelly-1", handler: "shelly", source: .zeroconf, uniqueId: "shellyplug-s"),
    ]
}
