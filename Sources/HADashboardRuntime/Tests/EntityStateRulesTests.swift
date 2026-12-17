@testable import HADashboardRuntime
import SwiftUI
import Testing

/// The frontend's rules for when an entity counts as active and which of the theme's colours it
/// takes, as `state_active.ts` and `state_color.ts` have them.
struct EntityStateRulesTests {
    // MARK: - Vocabulary

    @Test func theStatesAreSpelledAsTheServerSendsThem() {
        #expect(EntityActivityState.allCases.map(\.rawValue) == [
            "unavailable", "unknown", "on", "off", "disarmed", "idle", "closed", "not_home", "docked", "paused",
            "locked", "standby", "problem", "home", "open", "active", "0", "streaming", "recording",
        ])
    }

    @Test func theDomainsWhoseStateIsATimeAreTheFrontends() {
        let domains = Domain.allCases.filter(\.stateIsTimestamp).map(\.rawValue).sorted()
        #expect(domains == [
            "ai_task", "button", "conversation", "datetime", "event", "image", "infrared", "input_button", "notify",
            "radio_frequency", "scene", "stt", "tag", "tts", "wake_word",
        ])
    }

    @Test func theDomainsWithColoursOfTheirOwnAreTheFrontends() {
        let domains = Domain.allCases.filter(\.hasStateColor).map(\.rawValue).sorted()
        #expect(domains == [
            "alarm_control_panel", "alert", "automation", "binary_sensor", "calendar", "camera", "climate", "cover",
            "device_tracker", "fan", "group", "humidifier", "input_boolean", "lawn_mower", "light", "lock",
            "media_player", "person", "plant", "remote", "schedule", "script", "siren", "sun", "switch", "timer",
            "timer_list", "update", "vacuum", "valve", "water_heater", "weather",
        ])
    }

    // MARK: - Active

    @Test(arguments: [
        ("light.kitchen", "on", true), ("light.kitchen", "off", false),
        ("light.kitchen", "unavailable", false), ("sensor.temperature", "unknown", false),
        ("sensor.temperature", "21.5", true),
        ("alarm_control_panel.home", "disarmed", false), ("alarm_control_panel.home", "armed_away", true),
        ("alert.door", "off", true), ("alert.door", "idle", false), ("alert.door", "on", true),
        ("cover.blind", "closed", false), ("cover.blind", "opening", true),
        ("valve.garden", "closed", false), ("valve.garden", "open", true),
        ("person.ana", "not_home", false), ("person.ana", "home", true),
        ("device_tracker.phone", "not_home", false), ("device_tracker.phone", "work", true),
        ("lawn_mower.robot", "docked", false), ("lawn_mower.robot", "paused", false),
        ("lawn_mower.robot", "mowing", true),
        ("vacuum.robot", "idle", false), ("vacuum.robot", "cleaning", true),
        ("lock.front", "locked", false), ("lock.front", "unlocked", true), ("lock.front", "jammed", true),
        ("media_player.tv", "standby", false), ("media_player.tv", "idle", true),
        ("media_player.tv", "off", false),
        ("plant.ficus", "problem", true), ("plant.ficus", "ok", false),
        ("group.all", "home", true), ("group.all", "not_home", false),
        ("timer.eggs", "active", true), ("timer.eggs", "paused", false),
        ("timer_list.kitchen", "0", false), ("timer_list.kitchen", "2", true),
        ("camera.door", "streaming", true), ("camera.door", "idle", false),
        ("button.restart", "unknown", true), ("button.restart", "unavailable", false),
        ("scene.movie", "2026-01-01T10:00:00+00:00", true),
    ])
    func anEntityIsActiveWhenTheFrontendSaysSo(entityId: String, state: String, isActive: Bool) {
        #expect(EntityStateActivity.isActive(entityId: entityId, state: state) == isActive)
    }

    // MARK: - Colour

    @Test func anUnavailableEntityHasTheUnavailableColour() {
        #expect(EntityStateColor.properties(entityId: "light.kitchen", state: "unavailable", attributes: [:]) == [
            "--state-unavailable-color",
        ])
    }

    @Test(arguments: [
        ("70", "high"),
        ("100", "high"),
        ("69.9", "medium"),
        ("30", "medium"),
        ("29", "low"),
        ("0", "low"),
    ])
    func aBatteryIsColouredByItsLevel(state: String, level: String) {
        let properties = EntityStateColor.properties(
            entityId: "sensor.phone_battery",
            state: state,
            attributes: ["device_class": "battery"]
        )
        #expect(properties == ["--state-sensor-battery-\(level)-color"])
    }

    @Test func aBatteryThatIsNotANumberHasNoColour() {
        #expect(EntityStateColor.properties(
            entityId: "sensor.phone_battery",
            state: "charging",
            attributes: ["device_class": "battery"]
        ) == nil)
    }

    @Test func aDomainWithoutColoursHasNone() {
        #expect(EntityStateColor.properties(entityId: "sensor.temperature", state: "21", attributes: [:]) == nil)
        #expect(EntityStateColor.properties(entityId: "select.mode", state: "eco", attributes: [:]) == nil)
    }

    @Test func theColoursAreTriedFromTheMostSpecific() {
        #expect(EntityStateColor.properties(
            entityId: "binary_sensor.oven",
            state: "on",
            attributes: ["device_class": "heat"]
        ) == [
            "--state-binary_sensor-heat-on-color", "--state-binary_sensor-on-color",
            "--state-binary_sensor-active-color", "--state-active-color",
        ])
        #expect(EntityStateColor.properties(entityId: "lock.front", state: "locked", attributes: [:]) == [
            "--state-lock-locked-color", "--state-lock-inactive-color", "--state-inactive-color",
        ])
    }

    @Test func aStateIsSpelledAsAnIdentifierInAColoursName() {
        #expect(
            EntityStateColor.properties(entityId: "climate.hall", state: "heat_cool", attributes: [:])?.first
                == "--state-climate-heat_cool-color"
        )
        #expect(
            EntityStateColor.properties(entityId: "weather.home", state: "clear-night", attributes: [:])?.first
                == "--state-weather-clear_night-color"
        )
    }

    @Test func aGroupOfOneKindIsColouredLikeThatKind() {
        #expect(EntityStateColor.properties(
            entityId: "group.lights",
            state: "on",
            attributes: ["entity_id": ["light.a", "light.b"]]
        )?.first == "--state-light-on-color")
    }

    @Test func aGroupOfSeveralKindsOrOfAKindWithNoColourIsColouredAsAGroup() {
        let asAGroup = ["--state-group-on-color", "--state-group-active-color", "--state-active-color"]
        #expect(EntityStateColor.properties(
            entityId: "group.mixed",
            state: "on",
            attributes: ["entity_id": ["light.a", "switch.b"]]
        ) == asAGroup)
        #expect(EntityStateColor.properties(
            entityId: "group.sensors",
            state: "on",
            attributes: ["entity_id": ["sensor.a", "sensor.b"]]
        ) == asAGroup)
    }

    // MARK: - Slug

    @Test(arguments: [
        ("abc", "abc"), ("ABC", "abc"), ("abc DEF", "abc_def"), ("abc.DEF", "abc_def"), ("abc-DEF", "abc_def"),
        ("1,1", "11"), ("abc å DEF", "abc_a_def"), ("abc^^DEF", "abc_def"), ("_abc DEF", "abc_def"),
        ("abc DEF_", "abc_def"), ("abc---DEF---ghi", "abc_def_ghi"), ("___abc___DEF___ghi___", "abc_def_ghi"),
        ("___", "unknown"), ("", ""),
    ])
    func aStateBecomesAnIdentifierAsInTheFrontend(value: String, slug: String) {
        #expect(value.slugified == slug)
    }
}
