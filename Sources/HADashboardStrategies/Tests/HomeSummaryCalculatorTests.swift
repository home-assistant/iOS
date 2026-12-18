import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// What each home summary card says, worked out from the states of the entities it counts.
struct HomeSummaryCalculatorTests {
    private func status(
        _ summary: HomeSummary,
        _ card: [String: HADashboardValue] = [:],
        hass: HomeAssistantSnapshot = FixtureHome.snapshot,
        states overrides: [String: String] = [:]
    ) -> HomeSummaryStatus {
        let card = HADashboardHomeSummaryCard(value: HADashboardValue.object(card).merging([
            "type": "home-summary",
            "summary": .string(summary.rawValue),
        ]))
        return HomeSummaryCalculator(hass: hass).status(of: card) { entityId in
            overrides[entityId] ?? hass.states[entityId]?.state
        }
    }

    @Test func lightsCountTheOnesThatAreOnButNotAGroupAndItsMembersTwice() {
        // The ceiling light and the kitchen are on; the downstairs group holds both.
        #expect(status(.light) == .lights(on: 2))
        #expect(status(.light, states: ["light.porch": "on"]) == .lights(on: 3))
    }

    @Test func aGroupWithoutListedMembersCounts() {
        let card: [String: HADashboardValue] = ["hidden_entities": ["light.living_room_ceiling", "light.kitchen"]]
        #expect(status(.light, card) == .lights(on: 1))
    }

    @Test func aGroupNestedInAGroupIsFollowed() {
        var hass = FixtureHome.snapshot
        hass.states["light.everything"] = DashboardEntityState(
            entityId: "light.everything",
            state: "on",
            attributes: ["entity_id": ["light.downstairs"]]
        )
        // `everything` holds `downstairs`, which is listed, so it is dropped as well.
        #expect(status(.light, hass: hass) == .lights(on: 2))
    }

    @Test func climateIsTheRangeOfTheAreasTemperatures() {
        var hass = FixtureHome.snapshot
        hass.areas[1] = DashboardArea(
            areaId: "kitchen",
            name: "Kitchen",
            floorId: "ground",
            temperatureEntityId: "sensor.kitchen_temperature"
        )
        hass.states["sensor.kitchen_temperature"] = DashboardEntityState(
            entityId: "sensor.kitchen_temperature",
            state: "18"
        )
        #expect(status(.climate, hass: hass) == .temperatureRange(min: 18, max: 21.5))
        #expect(status(.climate, ["hidden_entities": ["sensor.kitchen_temperature"]], hass: hass)
            == .temperatureRange(min: 21.5, max: 21.5))
        #expect(status(.climate, hass: hass, states: ["sensor.kitchen_temperature": "unavailable"])
            == .temperatureRange(min: 21.5, max: 21.5))
    }

    @Test func climateWithoutReadingsSaysNothing() {
        #expect(status(.climate, states: ["sensor.living_room_temperature": "unknown"]) == HomeSummaryStatus.none)
    }

    @Test func securityCountsUnlockedLocksDisarmedAlarmsAndActiveWarnings() {
        #expect(status(.security) == .security(
            warnings: 0,
            unlockedLocks: 0,
            disarmedAlarms: 1,
            hasLocksOrAlarms: true
        ))
        let card: [String: HADashboardValue] = [
            "alert_entities": [
                ["entity": "binary_sensor.kitchen_window"],
                ["entity": "binary_sensor.hallway_smoke"],
                ["entity": "cover.garage_door", "severity": "warning"],
            ],
        ]
        let states = [
            "lock.garage": "jammed",
            "binary_sensor.kitchen_window": "on",
            "binary_sensor.hallway_smoke": "on",
            "cover.garage_door": "open",
        ]
        // The smoke sensor is a danger, so it is an alert rather than a warning.
        #expect(status(.security, card, states: states) == .security(
            warnings: 2,
            unlockedLocks: 1,
            disarmedAlarms: 1,
            hasLocksOrAlarms: true
        ))
    }

    @Test func securityWithoutLocksOrAlarmsSaysSo() {
        let card: [String: HADashboardValue] = ["hidden_entities": ["lock.garage", "alarm_control_panel.home"]]
        #expect(status(.security, card) == .security(
            warnings: 0,
            unlockedLocks: 0,
            disarmedAlarms: 0,
            hasLocksOrAlarms: false
        ))
    }

    @Test func alertsCountTheActiveOnes() {
        let card: [String: HADashboardValue] = [
            "alert_entities": [["entity": "alarm_control_panel.home"], ["entity": "binary_sensor.hallway_smoke"]],
        ]
        #expect(status(.alerts, card) == .alerts(active: 0))
        #expect(status(.alerts, card, states: ["alarm_control_panel.home": "triggered"]) == .alerts(active: 1))
        #expect(status(
            .alerts,
            card,
            states: ["binary_sensor.hallway_smoke": "on", "alarm_control_panel.home": "triggered"]
        )
            == .alerts(active: 2))
    }

    @Test func mediaPlayersCountTheOnesPlaying() {
        #expect(status(.mediaPlayers) == .mediaPlayers(playing: 1))
        #expect(status(.mediaPlayers, states: ["media_player.kitchen_speaker": "playing"]) == .mediaPlayers(playing: 2))
    }

    @Test func maintenanceCountsLowBatteriesProblemsAndUnavailableEntities() {
        // The remote's battery is low but charging, and the phone is left out.
        #expect(status(.maintenance) == .maintenance(lowBatteries: 0, problems: 1, unavailable: 0))
        #expect(status(.maintenance, states: ["binary_sensor.remote_charging": "off"])
            == .maintenance(lowBatteries: 1, problems: 1, unavailable: 0))
        #expect(status(.maintenance, states: ["sensor.coffee_machine_battery": "20"])
            == .maintenance(lowBatteries: 1, problems: 1, unavailable: 0))
        #expect(status(.maintenance, states: ["sensor.coffee_machine_battery": "unavailable"])
            == .maintenance(lowBatteries: 0, problems: 1, unavailable: 1))
    }

    @Test func aBinaryBatterySensorIsLowWhenOn() {
        var hass = FixtureHome.snapshot
        hass.states["binary_sensor.door_battery"] = DashboardEntityState(
            entityId: "binary_sensor.door_battery",
            state: "on",
            attributes: ["device_class": "battery"]
        )
        #expect(status(.maintenance, hass: hass) == .maintenance(lowBatteries: 1, problems: 1, unavailable: 0))
    }

    @Test func theHomeBatteryIsNotMaintenance() {
        var hass = FixtureHome.snapshot
        hass.energyPreferences = DashboardEnergyPreferences(
            hasGridConsumption: true,
            homeBatteryStateOfChargeEntities: ["sensor.coffee_machine_battery"]
        )
        #expect(status(.maintenance, hass: hass, states: ["sensor.coffee_machine_battery": "5"])
            == .maintenance(lowBatteries: 0, problems: 1, unavailable: 0))
    }

    @Test func personsCountTheOnesHome() {
        #expect(status(.persons) == .persons(home: 1))
        #expect(status(.persons, states: ["person.bruno": "not_home"]) == .persons(home: 0))
    }

    @Test func energyIsCountedElsewhere() {
        #expect(status(.energy) == HomeSummaryStatus.none)
        #expect(status(.unknown) == HomeSummaryStatus.none)
    }
}
