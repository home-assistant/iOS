#if os(tvOS)
@testable import HADashboardTVKit
import HAKit
import Testing

@MainActor
struct TVEntityControlsTests {
    private func controls(_ entity: HAEntity) -> [TVEntityControl] {
        let context = TVDashboardPreviewFixtures.context
        return TVEntityControls(
            presenter: context.presenter,
            dashboardStrings: context.strings,
            strings: TVDashboardStrings()
        ).controls(for: entity)
    }

    private func entity(_ id: String, _ state: String, _ attributes: [String: Any] = [:]) -> HAEntity {
        TVDashboardPreviewFixtures.entity(id, state, attributes)
    }

    private func stepper(
        _ id: String,
        in controls: [TVEntityControl]
    ) throws -> (value: String, down: TVEntityControl.Call?, up: TVEntityControl.Call?) {
        let control = try #require(controls.first { $0.id == id })
        guard case let .stepper(stepper) = control.kind else {
            throw NotAStepper()
        }
        return (stepper.value, stepper.decrease, stepper.increase)
    }

    private struct NotAStepper: Error {}

    private func call(_ id: String, in controls: [TVEntityControl]) -> TVEntityControl.Call? {
        if case let .button(_, call, _) = controls.first(where: { $0.id == id })?.kind {
            return call
        }
        return nil
    }

    @Test func aLightThatIsOnTurnsOffAndDims() throws {
        let controls = controls(entity("light.a", "on", ["brightness": 153]))
        #expect(call("power", in: controls) == .init(domain: .light, service: .turnOff))
        let brightness = try stepper("brightness", in: controls)
        #expect(brightness.value == "60%")
        #expect(brightness.down == .init(domain: .light, service: .turnOn, data: ["brightness_pct": 50]))
        #expect(brightness.up == .init(domain: .light, service: .turnOn, data: ["brightness_pct": 70]))
    }

    @Test func aLightIsNeverDimmedToNothing() throws {
        let low = try stepper("brightness", in: controls(entity("light.a", "on", ["brightness": 13])))
        #expect(low.down == .init(domain: .light, service: .turnOn, data: ["brightness_pct": 1]))
        let lowest = try stepper("brightness", in: controls(entity("light.a", "on", ["brightness": 1])))
        #expect(lowest.down == nil)
    }

    @Test func aLightThatIsOffOnlyTurnsOn() {
        let controls = controls(entity("light.a", "off"))
        #expect(controls.map(\.id) == ["power"])
        #expect(call("power", in: controls) == .init(domain: .light, service: .turnOn))
    }

    @Test func aThermostatStopsAtItsLimits() throws {
        let controls = controls(entity("climate.a", "heat", [
            "temperature": 30, "min_temp": 7, "max_temp": 30, "target_temp_step": 1, "hvac_modes": ["off", "heat"],
        ]))
        let temperature = try stepper("temperature", in: controls)
        #expect(temperature.up == nil)
        #expect(temperature.down == .init(domain: .climate, service: .setTemperature, data: ["temperature": 29]))
        #expect(call("mode-off", in: controls) == .init(
            domain: .climate, service: .setHvacMode, data: ["hvac_mode": "off"]
        ))
    }

    @Test func aPlayerOffersWhatItCanDo() throws {
        let controls = try controls(#require(TVDashboardPreviewFixtures.entities.first {
            $0.entityId == "media_player.speaker"
        }))
        #expect(controls.map(\.id) == ["playback", "media_previous_track", "media_next_track", "volume"])
        let volume = try stepper("volume", in: controls)
        #expect(volume.up == .init(domain: .mediaPlayer, service: .volumeSet, data: ["volume_level": 0.45]))
    }

    /// Focus is on a control by its id: were play and pause two, it would leave the one that goes.
    @Test func playAndPauseAreOneButton() {
        let features = 1 | 16384 | 128 | 256
        func ids(_ state: String) -> [String] {
            controls(entity("media_player.a", state, ["supported_features": features])).map(\.id)
        }
        #expect(ids("playing") == ["playback", "turn_off"])
        #expect(ids("paused") == ["playback", "turn_off"])
    }

    @Test func aCoverOpensStopsAndCloses() {
        let controls = controls(entity("cover.a", "open", ["current_position": 60, "supported_features": 15]))
        #expect(controls.map(\.id) == ["open", "stop", "close", "position"])
    }

    /// The server refuses what a cover or a valve does not say it can do.
    @Test func onlyWhatACoverOrAValveCanDoIsOffered() {
        func ids(_ id: String, _ features: Int) -> [String] {
            controls(entity(id, "open", ["current_position": 60, "supported_features": features])).map(\.id)
        }
        #expect(ids("cover.a", 1 | 2) == ["open", "close"])
        #expect(ids("cover.a", 8) == ["stop"])
        #expect(ids("cover.a", 0).isEmpty)
        #expect(ids("valve.a", 1 | 2 | 8) == ["open", "stop", "close"])
        #expect(ids("valve.a", 2) == ["close"])
    }

    @Test func aSelectMarksItsChoice() {
        let controls = controls(entity("select.a", "eco", ["options": ["eco", "boost"]]))
        #expect(options("option", in: controls).map(\.isOn) == [true, false])
    }

    @Test func buttonsThatFollowOneAnotherMakeARow() {
        let controls = controls(entity("cover.a", "open", ["current_position": 60, "supported_features": 15]))
        let groups = TVEntityControlGroup.groups(of: controls)
        #expect(groups.map { $0.controls.map(\.id) } == [["open", "stop", "close"], ["position"]])
        #expect(TVEntityDetailsView.level(of: controls) == 0.6)
    }

    @Test func aValueWithoutEndsHasNoPlaceBetweenThem() {
        let number = controls(entity("number.a", "5"))
        #expect(TVEntityDetailsView.level(of: number) == nil)
        #expect(TVEntityDetailsView.level(of: controls(entity("number.a", "5", ["min": 0, "max": 10]))) == 0.5)
    }

    @Test(arguments: ["light.a", "lock.a", "cover.a", "media_player.a", "climate.a"])
    func nothingIsOfferedWhileUnavailable(id: String) {
        #expect(controls(entity(id, "unavailable")).isEmpty)
    }

    private func options(_ id: String, in controls: [TVEntityControl]) -> [TVEntityControl.Option] {
        if case let .choice(_, options) = controls.first(where: { $0.id == id })?.kind {
            return options
        }
        return []
    }

    @Test func aColourLightOffersItsWhitesColoursAndEffects() {
        let controls = controls(entity("light.a", "on", [
            "brightness": 255, "supported_color_modes": ["color_temp", "hs"], "color_mode": "hs",
            "hs_color": [357, 90], "min_color_temp_kelvin": 2200, "max_color_temp_kelvin": 4000,
            "supported_features": 4, "effect_list": ["Rainbow", "None"], "effect": "None",
        ]))
        #expect(controls.map(\.id) == ["power", "brightness", "color_temp", "color", "effect"])
        let whites = options("color_temp", in: controls)
        #expect(whites.map(\.label) == ["2500 K", "3000 K", "3500 K", "4000 K"])
        // It is showing a colour, so none of the whites is its own.
        #expect(whites.filter(\.isOn).isEmpty)
        #expect(whites.first?.call == .init(domain: .light, service: .turnOn, data: ["color_temp_kelvin": 2500]))
        #expect(options("color", in: controls).filter(\.isOn).map(\.label) == ["Red"])
        #expect(options("effect", in: controls).map(\.call.data) == [["effect": "Rainbow"], ["effect": "None"]])
        #expect(options("effect", in: controls).map(\.isOn) == [false, true])
    }

    @Test func aFanOffersItsPresetsSwingAndDirection() {
        let controls = controls(entity("fan.a", "on", [
            "percentage": 50, "supported_features": 1 | 2 | 4 | 8, "preset_modes": ["auto", "sleep"],
            "preset_mode": "auto", "oscillating": true, "direction": "forward",
        ]))
        #expect(controls.map(\.id) == ["power", "speed", "preset_mode", "oscillating", "direction"])
        #expect(call("oscillating", in: controls) == .init(
            domain: .fan, service: .oscillate, data: ["oscillating": false]
        ))
        #expect(options("preset_mode", in: controls).last?.call == .init(
            domain: .fan, service: .setPresetMode, data: ["preset_mode": "sleep"]
        ))
    }

    @Test func aThermostatWithARangeMovesOneEndAtATime() throws {
        let controls = controls(entity("climate.a", "heat_cool", [
            "target_temp_low": 20, "target_temp_high": 20.5, "min_temp": 7, "max_temp": 30, "target_temp_step": 1,
        ]))
        let low = try stepper("target_temp_low", in: controls)
        #expect(low.down?.data == ["target_temp_low": 19, "target_temp_high": 20.5])
        #expect(low.up?.data == ["target_temp_low": 20.5, "target_temp_high": 20.5])
        let high = try stepper("target_temp_high", in: controls)
        #expect(high.up?.data == [
            "target_temp_low": 20,
            "target_temp_high": 21.5,
        ])
    }

    @Test func aHumidifierMovesItsTarget() throws {
        let controls = controls(entity("humidifier.a", "on", [
            "humidity": 58, "min_humidity": 30, "max_humidity": 60, "supported_features": 1,
            "available_modes": ["eco", "boost"], "mode": "eco",
        ]))
        #expect(controls.map(\.id) == ["power", "humidity", "mode"])
        let humidity = try stepper("humidity", in: controls)
        #expect(humidity.up?.data == ["humidity": 60])
    }

    @Test func aPlayerOffersItsSources() {
        let controls = controls(entity("media_player.a", "playing", [
            "supported_features": 2048, "source_list": ["TV", "Radio"], "source": "Radio",
        ]))
        #expect(options("source", in: controls).map(\.label) == ["TV", "Radio"])
        #expect(options("source", in: controls).map(\.isOn) == [false, true])
    }

    @Test func aHueNearTheEndOfTheWheelIsStillRed() {
        #expect(TVLightColor(hue: 356) == .red)
        #expect(TVLightColor(hue: 90) == nil)
        #expect(TVLightColor.allCases.filter { DashboardColorName(rawValue: $0.rawValue) == nil }.isEmpty)
    }

    @Test func aSensorIsOnlyRead() {
        #expect(controls(entity("sensor.a", "12")).isEmpty)
    }
}
#endif
