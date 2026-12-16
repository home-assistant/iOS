@testable import HomeAssistant
@testable import Shared
import Testing

/// The vocabularies the dashboard renderer shares with the server and the frontend: each value is
/// spelled as it arrives, and each answers what the renderer asks of it.
struct DashboardVocabularyTests {
    // MARK: - Alarm

    @Test func alarmModesAreNamedByTheStateTheyLeadTo() {
        #expect(AlarmMode.allCases.map(\.rawValue) == [
            "armed_home", "armed_away", "armed_night", "armed_vacation", "armed_custom_bypass", "disarmed",
        ])
    }

    @Test(arguments: [
        (AlarmMode.armedHome, Service.alarmArmHome, 1), (.armedAway, .alarmArmAway, 2),
        (.armedNight, .alarmArmNight, 4), (.armedCustomBypass, .alarmArmCustomBypass, 16),
        (.armedVacation, .alarmArmVacation, 32),
    ])
    func anAlarmModeKnowsItsActionAndTheFeatureItNeeds(mode: AlarmMode, service: Service, feature: Int) {
        #expect(mode.service == service)
        #expect(mode.requiredFeature == feature)
    }

    @Test func disarmingNeedsNoFeature() {
        #expect(AlarmMode.disarmed.service == .alarmDisarm)
        #expect(AlarmMode.disarmed.requiredFeature == nil)
    }

    @Test func anAlarmOffersTheModesItSupportsInTheOrderAskedFor() {
        // Home (1) and night (4).
        #expect(AlarmMode.supported(by: 5, in: AlarmMode.detailsOrder) == [.armedHome, .armedNight, .disarmed])
        #expect(AlarmMode.supported(by: 5, in: AlarmMode.featureOrder) == [.disarmed, .armedNight, .armedHome])
        #expect(AlarmMode.supported(by: 0, in: AlarmMode.detailsOrder) == [.disarmed])
        #expect(Set(AlarmMode.detailsOrder) == Set(AlarmMode.allCases))
        #expect(Set(AlarmMode.featureOrder) == Set(AlarmMode.allCases))
    }

    @Test func anAlarmOnItsWayIntoAModeIsInTransition() {
        #expect(AlarmTransitionState.allCases.map(\.rawValue) == ["triggered", "arming", "pending"])
        #expect(AlarmTransitionState.contains("arming"))
        #expect(!AlarmTransitionState.contains("armed_home"))
        #expect(!AlarmTransitionState.contains(nil))
    }

    // MARK: - Lights

    @Test func lightColorModesAreSpelledAsTheServerSendsThem() {
        #expect(Set(LightColorMode.allCases.map(\.rawValue)) == [
            "onoff", "brightness", "color_temp", "hs", "xy", "rgb", "rgbw", "rgbww", "white", "unknown",
        ])
        #expect(LightColorMode(mode: "something_new") == .unknown)
    }

    @Test func aLightCanBeDimmedWhenOneOfItsModesHasBrightness() {
        #expect(!LightColorMode.modes(from: ["onoff"]).supportBrightness)
        #expect(!LightColorMode.modes(from: nil).supportBrightness)
        #expect(!LightColorMode.modes(from: ["something_new"]).supportBrightness)
        #expect(LightColorMode.modes(from: ["brightness"]).supportBrightness)
        #expect(LightColorMode.modes(from: ["onoff", "color_temp"]).supportBrightness)
    }

    @Test func aLightHasColourWhenOneOfItsModesSetsOne() {
        #expect(LightColorMode.modes(from: ["hs", "color_temp"]).supportColor)
        #expect(LightColorMode.modes(from: ["rgbww"]).supportColor)
        #expect(!LightColorMode.modes(from: ["color_temp", "brightness", "white"]).supportColor)
    }

    // MARK: - Vacuum

    @Test func vacuumStatesAreSpelledAsTheServerSendsThem() {
        #expect(Set(VacuumState.allCases.map(\.rawValue)) == [
            "cleaning", "returning", "paused", "docked", "error", "idle", "unknown",
        ])
        #expect(VacuumState(state: "cleaning") == .cleaning)
        #expect(VacuumState(state: "mopping") == .unknown)
    }

    // MARK: - Domains

    @Test func theDomainOfAnEntityIsReadFromItsId() {
        #expect(Domain(entityId: "light.ceiling") == .light)
        #expect(Domain(entityId: "input_boolean.guest_mode") == .inputBoolean)
        #expect(Domain(entityId: "not_a_domain.thing") == nil)
    }

    @Test func detailsThatStayTheFrontends() {
        let domains = Domain.allCases.filter(\.hasFrontendOnlyDetails)
        #expect(Set(domains) == [.camera, .calendar, .todo, .image, .weather, .conversation, .assistSatellite, .event])
    }

    @Test func detailsThatAreOneSwitch() {
        #expect(Set(Domain.allCases.filter(\.detailsAreASwitch)) == [
            .switch,
            .inputBoolean,
            .siren,
            .automation,
            .group,
        ])
    }

    @Test func detailsThatFitHalfAScreen() {
        #expect(Set(Domain.allCases.filter(\.hasCompactDetails)) == [
            .scene, .script, .button, .inputButton, .number, .inputNumber,
        ])
    }

    @Test func rowsDrawnWithASwitch() {
        #expect(Set(Domain.allCases.filter(\.hasToggleRow)) == [
            .automation, .fan, .group, .humidifier, .inputBoolean, .light, .remote, .siren, .switch,
        ])
    }

    @Test func domainsATapToggles() {
        // The frontend's `DOMAINS_TOGGLE`.
        #expect(Set(Domain.allCases.filter(\.togglesOnTap)) == [
            .fan, .inputBoolean, .light, .switch, .group, .automation, .humidifier, .valve,
        ])
    }

    @Test func domainsATapPresses() {
        #expect(Set(Domain.allCases.filter(\.tileIconPresses)) == [.button, .inputButton, .scene])
    }

    // MARK: - States

    @Test func statesAreGroupedByWhatTheyMeanToAControl() {
        #expect(Domain.State.unreadable.contains(state: "unavailable"))
        #expect(Domain.State.unreadable.contains(state: "unknown"))
        #expect(!Domain.State.unreadable.contains(state: "on"))
        #expect(!Domain.State.unreadable.contains(state: nil))
        #expect(Domain.State.locked.contains(state: "locking"))
        #expect(!Domain.State.locked.contains(state: "unlocked"))
        #expect(Domain.State.unlocked.contains(state: "opening"))
        #expect(!Domain.State.unlocked.contains(state: "jammed"))
        #expect(Domain.State.notPlaying.contains(state: "off"))
        #expect(!Domain.State.notPlaying.contains(state: "playing"))
    }

    // MARK: - Covers

    @Test(arguments: ["awning", "door", "gate", "curtain"])
    func aCoverOfTheseClassesOpensSideways(deviceClass: String) {
        #expect(DeviceClass.opensSideways(deviceClass))
    }

    @Test func otherCoversOpenUpwards() {
        #expect(!DeviceClass.opensSideways("blind"))
        #expect(!DeviceClass.opensSideways("garage"))
        #expect(!DeviceClass.opensSideways(nil))
        #expect(!DeviceClass.opensSideways("something_new"))
    }

    // MARK: - Attributes

    @Test func measuredAttributesAreSpelledAsTheServerSendsThem() {
        #expect(Set(MeasuredAttribute.allCases.map(\.rawValue)) == [
            "brightness", "current_position", "current_tilt_position", "percentage", "current_humidity", "humidity",
            "battery_level", "current_temperature", "temperature", "target_temp_low", "target_temp_high",
            "apparent_temperature",
        ])
    }

    @Test func aMeasuredAttributeKnowsItsUnitAndWhenItMeansSomething() {
        #expect(MeasuredAttribute.brightness.unit == .brightness)
        #expect(MeasuredAttribute.batteryLevel.unit == .percentage)
        #expect(MeasuredAttribute.targetTemperatureLow.unit == .temperature)
        #expect(MeasuredAttribute.allCases.filter(\.needsEntityOn) == [.brightness, .percentage])
    }

    // MARK: - Server components

    @Test func serverComponentsAreNamedAsTheServerListsThem() {
        #expect(ServerComponent.allCases.map(\.rawValue) == ["energy", "usage_prediction", "conversation"])
    }
}
