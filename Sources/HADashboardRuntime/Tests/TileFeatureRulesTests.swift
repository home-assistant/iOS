import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// The rules of the light, media, fan, humidifier, timer, forecast, area and gauge features, as
/// the frontend's card features apply them.
struct TileFeatureRulesTests {
    // MARK: - Vocabularies

    /// The names a feature's configuration and the server use: a changed one would read every
    /// configuration wrong.
    @Test func theNamesAreTheFrontends() {
        #expect(AreaControlDomain.allCases.map(\.rawValue) == [
            "light", "fan", "cover-shutter", "cover-blind", "cover-curtain", "cover-shade", "cover-awning",
            "cover-garage", "cover-gate", "cover-door", "cover-window", "cover-damper", "switch",
        ])
        #expect(TimerAction.allCases.map(\.rawValue) == ["start", "pause", "cancel", "finish"])
        #expect(TimerAction.defaults == [.start, .pause, .cancel])
        #expect(FanOscillation.allCases.map(\.rawValue) == ["no", "yes"])
        #expect(HumidifierPower.allCases.map(\.rawValue) == ["off", "on"])
    }

    @Test func eachAreaControlWorksItsDomainAndDeviceClass() {
        #expect(AreaControlDomain.light.domain == .light && AreaControlDomain.light.deviceClass == nil)
        #expect(AreaControlDomain.switch.domain == .switch)
        #expect(AreaControlDomain.coverGarage.domain == .cover && AreaControlDomain.coverGarage.deviceClass == .garage)
        #expect(
            AreaControlDomain.allCases.filter { $0.domain == .cover }
                .map { "cover-\($0.deviceClass?.rawValue ?? "")" } == AreaControlDomain.allCases
                .filter { $0.domain == .cover }.map(\.rawValue)
        )
    }

    // MARK: - Lights

    @Test func aLightShowsTheColourFeaturesItsModesAllow() throws {
        let white = try #require(Fixtures.entity("light.desk", "on", ["supported_color_modes": ["color_temp"]]))
        let colour = try #require(Fixtures.entity("light.strip", "on", ["supported_color_modes": ["hs"]]))
        let dimmer = try #require(Fixtures.entity("light.hall", "on", ["supported_color_modes": ["brightness"]]))
        let notALight = try #require(Fixtures.entity("switch.desk", "on", ["supported_color_modes": ["hs"]]))
        #expect(LightColorRules.supportsColorTemperature(white) && !LightColorRules.supportsColor(white))
        #expect(LightColorRules.supportsColor(colour) && !LightColorRules.supportsColorTemperature(colour))
        #expect(LightColorRules.supportsFavoriteColors(white) && LightColorRules.supportsFavoriteColors(colour))
        #expect(!LightColorRules.supportsFavoriteColors(dimmer))
        #expect(!LightColorRules.supportsColor(notALight))
    }

    @Test func aLightWithoutItsOwnRangeOfWhitesTakesTheFrontendsDefault() throws {
        let light = try #require(Fixtures.entity("light.desk", "on", [:]))
        #expect(LightColorRules.kelvinRange(light) == 2700 ... 6500)
        let own = try #require(Fixtures.entity("light.desk", "on", [
            "min_color_temp_kelvin": 2200, "max_color_temp_kelvin": 4000, "color_temp_kelvin": 3000,
        ]))
        #expect(LightColorRules.kelvinRange(own) == 2200 ... 4000)
        #expect(LightColorRules.kelvin(own) == 3000)
        #expect(LightColorRules.data(kelvin: 3123.6) == ["color_temp_kelvin": .number(3124)])
    }

    @Test func movingTheHueKeepsTheSaturationOfAColourOnly() throws {
        let coloured = try #require(Fixtures.entity("light.strip", "on", [
            "color_mode": "hs", "hs_color": [120, 40],
        ]))
        #expect(LightColorRules.data(hue: 200.4, of: coloured) == ["hs_color": .array([.number(200), .number(40)])])
        // A white has a saturation too, but a new hue on it is a full colour.
        let white = try #require(Fixtures.entity("light.strip", "on", [
            "color_mode": "color_temp", "hs_color": [30, 20],
        ]))
        #expect(LightColorRules.data(hue: 200, of: white) == ["hs_color": .array([.number(200), .number(100)])])
        #expect(LightColorRules.data(saturation: 55.6, of: coloured) == [
            "hs_color": .array([.number(120), .number(56)]),
        ])
        let off = try #require(Fixtures.entity("light.strip", "off", [:]))
        #expect(LightColorRules.data(saturation: 50, of: off) == ["hs_color": .array([.number(0), .number(50)])])
    }

    @Test func theColourFeatureShowsTheSlidersItAsksFor() {
        #expect(LightColorRules.shows(nil) == (true, false))
        #expect(LightColorRules.shows(.hue) == (true, false))
        #expect(LightColorRules.shows(.saturation) == (false, true))
        #expect(LightColorRules.shows(.hueSaturation) == (true, true))
        #expect(LightColorRules.shows(.unknown) == (true, true))
    }

    // MARK: - Media players

    @Test func thePlayerVolumeIsAPercentageAndTheMuteButtonFollowsTheFeatures() throws {
        // Volume set and mute.
        let player = try #require(Fixtures.entity("media_player.tv", "playing", [
            "supported_features": 4 | 8, "volume_level": 0.456, "is_volume_muted": true,
        ]))
        #expect(MediaPlayerVolume.supports(player))
        #expect(MediaPlayerVolume.percentage(of: player) == 46)
        #expect(MediaPlayerVolume.showsMuteButton(player, option: nil))
        #expect(!MediaPlayerVolume.showsMuteButton(player, option: false))
        #expect(MediaPlayerVolume.isMuted(player))
        #expect(MediaPlayerVolume.muteIcon(isMuted: true) == .volumeOffIcon)
        #expect(MediaPlayerVolume.muteIcon(isMuted: false) == .volumeHighIcon)
        #expect(MediaPlayerVolume.muteData(player) == ["is_volume_muted": .bool(false)])
        #expect(MediaPlayerVolume.data(percentage: 30) == ["volume_level": .number(0.3)])
        #expect(MediaPlayerVolume.data(percentage: 120) == ["volume_level": .number(1)])
        #expect(MediaPlayerVolume.data(percentage: -5) == ["volume_level": .number(0)])
        #expect(MediaPlayerVolume.defaultStep == 5)

        let muteOnly = try #require(Fixtures.entity("media_player.tv", "on", ["supported_features": 8]))
        #expect(!MediaPlayerVolume.supports(muteOnly))
        let setOnly = try #require(Fixtures.entity("media_player.tv", "on", ["supported_features": 4]))
        #expect(!MediaPlayerVolume.showsMuteButton(setOnly, option: true))
        #expect(MediaPlayerVolume.percentage(of: setOnly) == nil)
    }

    // MARK: - Fans and humidifiers

    @Test func aFansDirectionIsPickedFromItsTwoWays() throws {
        let mode = try #require(ModeSelectFeature(kind: .fanDirection))
        let fan = try #require(Fixtures.entity("fan.ceiling", "on", ["supported_features": 4, "direction": "reverse"]))
        let withoutDirection = try #require(Fixtures.entity("fan.ceiling", "on", ["supported_features": 1]))
        #expect(mode.supports(fan) && !mode.supports(withoutDirection))
        #expect(mode.modes(of: fan, chosen: nil) == ["forward", "reverse"])
        #expect(mode.value(of: fan) == "reverse")
        #expect(mode.drawsIcons(style: nil) && !mode.drawsIcons(style: .dropdown))
        #expect(mode.service == .setDirection && mode.data(for: "forward") == ["direction": .string("forward")])
        #expect(mode.defaultIcon(for: "forward") == .rotateRightIcon)
        #expect(mode.defaultIcon(for: "reverse") == .rotateLeftIcon)
        #expect(ModeSelectFeature(kind: .fanPresetModes)?.defaultIcon(for: "forward") == nil)
    }

    @Test func aFanOscillatesWhenItSaysSo() throws {
        let fan = try #require(Fixtures.entity("fan.desk", "on", ["supported_features": 2, "oscillating": true]))
        let still = try #require(Fixtures.entity("fan.desk", "on", ["supported_features": 1]))
        #expect(FanOscillation.supports(fan) && !FanOscillation.supports(still))
        #expect(FanOscillation(fan) == .yes && FanOscillation(still) == .no)
        #expect(FanOscillation.yes.data == ["oscillating": .bool(true)])
        #expect(FanOscillation.no.data == ["oscillating": .bool(false)])
        #expect(FanOscillation.yes.icon == .arrowOscillatingIcon && FanOscillation.no.icon == .arrowOscillatingOffIcon)
    }

    @Test func aHumidifierIsSetBetweenItsLimitsOrTheWholeRange() throws {
        let humidifier = try #require(Fixtures.entity("humidifier.bedroom", "on", [
            "humidity": 45, "min_humidity": 30, "max_humidity": 80,
        ]))
        let target = try #require(HumidifierTargetHumidity(humidifier))
        #expect(target.value == 45 && target.min == 30 && target.max == 80)
        let plain = try #require(Fixtures.entity("humidifier.bedroom", "off", [:]))
        #expect(HumidifierTargetHumidity(plain).map { [$0.min, $0.max] } == [0, 100])
        #expect(HumidifierTargetHumidity.step == 1)
        #expect(HumidifierTargetHumidity.data(50) == ["humidity": .number(50)])
        let climate = try #require(Fixtures.entity("climate.bedroom", "heat", ["humidity": 45]))
        #expect(HumidifierTargetHumidity(climate) == nil)
        #expect(HumidifierPower.supports(humidifier) && !HumidifierPower.supports(climate))
        #expect(HumidifierPower.on.service == .turnOn && HumidifierPower.off.service == .turnOff)
        #expect(HumidifierPower.on.icon == .waterPercentIcon && HumidifierPower.off.icon == .powerIcon)
    }

    // MARK: - Timers

    @Test func aTimersButtonsFollowItsState() throws {
        let strings = DashboardStrings()
        let idle = try #require(Fixtures.entity("timer.laundry", "idle"))
        #expect(FeatureCommands.timer(idle, actions: nil, strings: strings) == [
            FeatureCommandButton(id: "start", icon: .playIcon, label: "Start", service: .start, isDisabled: false),
            FeatureCommandButton(id: "pause", icon: .pauseIcon, label: "Pause", service: .pause, isDisabled: true),
            FeatureCommandButton(id: "cancel", icon: .stopIcon, label: "Cancel", service: .cancel, isDisabled: true),
        ])
        let active = try #require(Fixtures.entity("timer.laundry", "active"))
        #expect(FeatureCommands.timer(active, actions: ["finish", "start", "dance"], strings: strings) == [
            FeatureCommandButton(
                id: "finish", icon: .flagCheckeredIcon, label: "Finish", service: .finish, isDisabled: false
            ),
            FeatureCommandButton(id: "start", icon: .restartIcon, label: "Restart", service: .start, isDisabled: false),
        ])
        let paused = try #require(Fixtures.entity("timer.laundry", "paused"))
        #expect(FeatureCommands.timer(paused, actions: nil, strings: strings).map(\.isDisabled) == [
            false, true, false,
        ])
        let unavailable = try #require(Fixtures.entity("timer.laundry", "unavailable"))
        #expect(FeatureCommands.timer(unavailable, actions: nil, strings: strings).map(\.isDisabled) == [
            true,
            true,
            true,
        ])
    }

    @Test func aTimersPresetsAreItsSavedOnesWholeAndOnce() {
        let entry = HADashboardValue(any: ["options": ["timer": ["presets": [300, 59.7, 300, 0, -10, 5400]]]])
        #expect(TimerPresets.presets(entry: entry) == [300, 59, 5400])
        #expect(TimerPresets.presets(entry: nil).isEmpty)
        #expect(TimerPresets.presets(entry: HADashboardValue(any: ["options": [:] as [String: Any]])).isEmpty)
        #expect(TimerPresets.data(seconds: 300) == ["duration": .number(300)])
    }

    @Test func aPresetIsWrittenAsAClockOrInSeconds() {
        let locale = Locale(identifier: "en_US")
        #expect(TimerPresets.label(seconds: 5400, locale: locale) == "1:30:00")
        #expect(TimerPresets.label(seconds: 90000, locale: locale) == "25:00:00")
        #expect(TimerPresets.label(seconds: 300, locale: locale) == "5:00")
        #expect(TimerPresets.label(seconds: 65, locale: locale) == "1:05")
        #expect(TimerPresets.label(seconds: 45, locale: locale) == "45 seconds")
    }

    // MARK: - Forecasts

    /// Daily and hourly forecasts.
    private static let weatherFeatures = 1 | 2

    private static func steps(_ entries: [[String: Any]]) -> [WeatherPresentation.Step] {
        ForecastFeature.steps(entries.map { HADashboardValue(any: $0) })
    }

    @Test func aForecastFeatureFollowsTheForecastItAsksForIfTheEntityGivesIt() throws {
        let weather = try #require(Fixtures.entity("weather.home", "sunny", ["supported_features": 2 | 4]))
        #expect(ForecastFeature.supports(weather))
        #expect(ForecastFeature.resolution(of: weather, configured: nil) == .twiceDaily)
        #expect(ForecastFeature.resolution(of: weather, configured: .hourly) == .hourly)
        #expect(ForecastFeature.resolution(of: weather, configured: .daily) == .twiceDaily)
        let noForecast = try #require(Fixtures.entity("weather.home", "sunny", [:]))
        #expect(!ForecastFeature.supports(noForecast))
        #expect(ForecastFeature.resolution(of: noForecast, configured: .daily) == nil)
        let sensor = try #require(Fixtures.entity("sensor.home", "1", ["supported_features": 1]))
        #expect(!ForecastFeature.supports(sensor))
    }

    @Test func theUnitsComeFromTheEntityElseTheServer() throws {
        let weather = try #require(Fixtures.entity("weather.home", "sunny", ["temperature_unit": "°F"]))
        let plain = try #require(Fixtures.entity("weather.home", "sunny", [:]))
        #expect(ForecastFeature.isFahrenheit(weather, unitSystem: ["temperature": "°C"]))
        #expect(!ForecastFeature.isFahrenheit(plain, unitSystem: ["temperature": "°C"]))
        #expect(ForecastFeature.isImperialPrecipitation(plain, unitSystem: ["length": "mi"]))
        #expect(!ForecastFeature.isImperialPrecipitation(plain, unitSystem: ["length": "km"]))
        let inches = try #require(Fixtures.entity("weather.home", "sunny", ["precipitation_unit": "in"]))
        #expect(ForecastFeature.isImperialPrecipitation(inches, unitSystem: ["length": "km"]))
    }

    @Test func eachDayIsABarFromItsLowToItsHighOnTheWeeksScale() {
        let steps = Self.steps([
            ["datetime": "2026-12-14T12:00:00Z", "temperature": 22, "templow": 12],
            ["datetime": "2026-12-15T12:00:00Z", "temperature": 17, "templow": 7],
            ["datetime": "2026-12-16T12:00:00Z", "temperature": 15],
            ["datetime": "2026-12-17T12:00:00Z", "temperature": 20, "templow": 10],
        ])
        let kept = ForecastFeature.temperatureSteps(steps, type: .daily, days: 2)
        #expect(kept.map(\.temperature) == [22, 17])
        #expect(ForecastFeature.temperatureSteps(steps, type: .twiceDaily, days: 2).count == 3)
        #expect(ForecastFeature.temperatureSteps(steps, type: .daily, days: nil).count == 3)
        let bars = ForecastFeature.temperatureBars(kept, isFahrenheit: false)
        #expect(bars.map(\.slot) == [0, 1])
        #expect(bars.map(\.low) == [1 / 3, 0])
        #expect(bars.map(\.high) == [1, 2 / 3])
        // The frontend's `getRelativeGradient(12, 22, 3)`, warmest at the top.
        #expect(bars.first?.colors == ["#d5bc2b", "#c7c74d", "#b3c86a"])
        // The same day in °F is painted as the same day in °C.
        let fahrenheit = Self.steps([["datetime": "2026-12-14T12:00:00Z", "temperature": 71.6, "templow": 53.6]])
        #expect(ForecastFeature.temperatureBars(fahrenheit, isFahrenheit: true).first?.colors == [
            "#d5bc2b", "#c7c74d", "#b3c86a",
        ])
    }

    @Test func aFlatWeekStillHasARange() {
        let steps = Self.steps([["datetime": "2026-12-14T12:00:00Z", "temperature": 10, "templow": 10]])
        let bars = ForecastFeature.temperatureBars(steps, isFahrenheit: false)
        #expect(bars.map(\.low) == [0.5] && bars.map(\.high) == [0.5])
    }

    @Test func thePaletteIsTheFrontends() {
        #expect(TemperaturePalette.hex(TemperaturePalette.rgb(celsius: -20)) == "#249df2")
        #expect(TemperaturePalette.hex(TemperaturePalette.rgb(celsius: 0.5)) == "#22ade5")
        #expect(TemperaturePalette.hex(TemperaturePalette.rgb(celsius: 100)) == "#c82c1d")
        #expect(TemperaturePalette.absoluteGradient(low: 10, high: 20) == [
            "#e6ba22", "#ccc33f", "#a8c977", "#79c99b", "#43c9c0",
        ])
        #expect(TemperaturePalette.relativeGradient(low: -2, high: 4, count: 3) == ["#22aee3", "#22aee4", "#22aee4"])
    }

    @Test func precipitationFillsABarAgainstAFloorOrTheWettestDay() {
        let steps = Self.steps([
            ["datetime": "2026-12-14T12:00:00Z", "precipitation": 5, "precipitation_probability": 80],
            ["datetime": "2026-12-15T12:00:00Z", "precipitation": 0, "precipitation_probability": 10],
            ["datetime": "2026-12-16T12:00:00Z"],
        ])
        // Below the 10 mm a day fills, a bar is in proportion to it.
        #expect(ForecastFeature.precipitationBars(steps, kind: nil, type: .daily, isImperial: false) == [
            ForecastBarValue(slot: 0, low: 0, high: 0.5),
            ForecastBarValue(slot: 1, low: 0, high: 0),
            ForecastBarValue(slot: 2, low: 0, high: 0),
        ])
        // A wetter day than that is the scale.
        let wet = Self.steps([
            ["datetime": "2026-12-14T12:00:00Z", "precipitation": 20],
            ["datetime": "2026-12-15T12:00:00Z", "precipitation": 5],
        ])
        #expect(
            ForecastFeature.precipitationBars(wet, kind: .amount, type: .daily, isImperial: false)
                .map(\.high) == [1, 0.25]
        )
        #expect(
            ForecastFeature.precipitationBars(steps, kind: .probability, type: .daily, isImperial: true)
                .map(\.high) == [0.8, 0.1, 0]
        )
        #expect(ForecastFeature.referenceAmount(.hourly, isImperial: false) == 2.5)
        #expect(ForecastFeature.referenceAmount(.twiceDaily, isImperial: true) == 0.25)
        #expect(ForecastFeature.referenceAmount(.daily, isImperial: true) == 0.4)
        #expect(ForecastFeature.precipitationSteps(steps, type: .daily, days: 2).count == 2)
    }

    @Test func hourlyPrecipitationStandsInTheSlotOfItsHourFromTheNextWholeOne() throws {
        let now = try #require(WeatherPresentation.date(from: "2026-12-14T10:20:00Z"))
        let steps = Self.steps([
            ["datetime": "2026-12-14T10:00:00Z", "precipitation": 1],
            ["datetime": "2026-12-14T11:00:00Z", "precipitation": 1.25],
            ["datetime": "2026-12-14T13:00:00Z", "precipitation": 0],
            ["datetime": "2026-12-14T15:00:00Z", "precipitation": 5],
        ])
        #expect(ForecastFeature.hourlyPrecipitationBars(steps, kind: nil, now: now, hours: 4, isImperial: false) == [
            ForecastBarValue(slot: 0, low: 0, high: 0.5),
            ForecastBarValue(slot: 2, low: 0, high: 0),
        ])
    }

    @Test func theHourlyLineStartsNowAndEndsAtTheLastWholeHour() throws {
        let now = try #require(WeatherPresentation.date(from: "2026-12-14T10:30:00Z"))
        let steps = Self.steps([
            ["datetime": "2026-12-14T10:00:00Z", "temperature": 30],
            ["datetime": "2026-12-14T11:00:00Z", "temperature": 12],
            ["datetime": "2026-12-14T12:00:00Z", "temperature": 14],
            ["datetime": "2026-12-14T13:00:00Z", "temperature": 99],
        ])
        let line = try #require(ForecastFeature.hourlyTemperature(
            steps, current: 10, now: now, hours: 2, isFahrenheit: false
        ))
        // 10:30, 11:00 and 12:00, which is the last whole hour two hours from now.
        #expect(line.points.map { ($0.x * 1000).rounded() / 1000 } == [0, 0.333, 1])
        // From 9.6 to 14.4 with the margins, then from 9.12 to 14.88 with the graph's own; the area
        // under the line is filled to the bottom.
        #expect(line.baseline == 1)
        #expect(line.points.map { ($0.y * 1000).rounded() / 1000 } == [0.847, 0.5, 0.153])
        #expect(line.colors.count == 5)
        #expect(ForecastFeature.hourlyTemperature([], current: nil, now: now, hours: 2, isFahrenheit: false) == nil)

        let freezing = try #require(ForecastFeature.hourlyTemperature(
            [], current: -5, now: now, hours: 2, isFahrenheit: false
        ))
        #expect(freezing.baseline == 0)
    }

    @Test func theLabelsNameTheDaysAndHours() throws {
        let utc = try #require(TimeZone(identifier: "UTC"))
        let locale = Locale(identifier: "en_US")
        let steps = Self.steps([
            ["datetime": "2026-12-14T06:00:00Z"],
            ["datetime": "2026-12-14T18:00:00Z"],
            ["datetime": "2026-12-15T06:00:00Z"],
            ["datetime": "2026-12-15T18:00:00Z"],
        ])
        #expect(ForecastFeature.dayLabels(steps, type: .twiceDaily, locale: locale, timeZone: utc) == ["M", "T"])
        #expect(ForecastFeature.dayLabels(steps, type: .daily, locale: locale, timeZone: utc) == ["M", "M", "T", "T"])

        let now = try #require(WeatherPresentation.date(from: "2026-12-14T10:30:00Z"))
        /// The system puts a narrow space before AM and PM.
        func spaced(_ label: String) -> String {
            label.replacingOccurrences(of: "\u{202F}", with: " ")
        }
        #expect(
            ForecastFeature.hourLabels(now: now, hours: 8, locale: locale, timeZone: utc, usesAmPm: true)
                .map(spaced) == ["10 AM", "12 PM", "2 PM", "4 PM"]
        )
        #expect(
            ForecastFeature.hourLabels(now: now, hours: nil, locale: locale, timeZone: utc, usesAmPm: false)
                == ["10", "16", "22", "04"]
        )
        #expect(
            ForecastFeature.hourSlotLabels(now: now, hours: 8, locale: locale, timeZone: utc, usesAmPm: true)
                .mapValues(spaced) == [0: "11 AM", 2: "1 PM", 4: "3 PM", 6: "5 PM"]
        )
    }

    // MARK: - Areas

    private static let areaHass = HomeAssistantSnapshot(
        entities: [
            .init(entityId: "light.ceiling", areaId: "living_room"),
            .init(entityId: "light.lamp", deviceId: "lamp"),
            .init(entityId: "light.hidden", areaId: "living_room", isHidden: true),
            .init(entityId: "light.identify", areaId: "living_room", entityCategory: "config"),
            .init(entityId: "light.kitchen", areaId: "kitchen"),
            .init(entityId: "cover.blinds", areaId: "living_room"),
            .init(entityId: "cover.shutter", areaId: "living_room"),
            .init(entityId: "switch.tv", areaId: "living_room"),
            .init(entityId: "fan.ceiling", areaId: "living_room"),
        ],
        devices: [.init(id: "lamp", areaId: "living_room")],
        areas: [.init(areaId: "living_room", name: "Living room"), .init(areaId: "kitchen", name: "Kitchen")]
    )

    private static let areaStates: [String: HAEntity] = Dictionary(uniqueKeysWithValues: [
        Fixtures.entity("light.ceiling", "on"),
        Fixtures.entity("light.lamp", "off"),
        Fixtures.entity("light.hidden", "on"),
        Fixtures.entity("light.identify", "on"),
        Fixtures.entity("light.kitchen", "off"),
        Fixtures.entity("cover.blinds", "closed", ["device_class": "blind"]),
        Fixtures.entity("cover.shutter", "opening", ["device_class": "shutter"]),
        Fixtures.entity("switch.tv", "off"),
        Fixtures.entity("fan.ceiling", "off"),
    ].compactMap { $0 }.map { ($0.entityId, $0) })

    @Test func anAreaHasAButtonForEachKindItHasUpToFour() {
        let buttons = AreaControls.buttons(
            controls: nil, areaId: "living_room", excluding: nil, hass: Self.areaHass, state: { Self.areaStates[$0] }
        )
        #expect(buttons == [
            AreaControlButton(
                control: .light, entityIds: ["light.ceiling", "light.lamp"], state: "on", isActive: true
            ),
            AreaControlButton(control: .fan, entityIds: ["fan.ceiling"], state: "off", isActive: false),
            AreaControlButton(control: .coverShutter, entityIds: ["cover.shutter"], state: "opening", isActive: true),
            AreaControlButton(control: .coverBlind, entityIds: ["cover.blinds"], state: "closed", isActive: false),
        ])
    }

    @Test func theButtonsTheFeatureNamesAreInItsOrderWithoutALimit() {
        let buttons = AreaControls.buttons(
            controls: [
                .domain("switch"),
                .entity("light.kitchen"),
                .domain("light"),
                .domain("cover-garage"),
                .domain("fan"),
                .domain("cover-blind"),
                .domain("light.lamp"),
                .entity("light.gone"),
            ],
            areaId: "living_room",
            excluding: ["light.lamp"],
            hass: Self.areaHass,
            state: { Self.areaStates[$0] }
        )
        #expect(buttons.map(\.id) == ["switch", "light.kitchen", "light", "fan", "cover-blind"])
        #expect(buttons.first { $0.id == "light" }?.entityIds == ["light.ceiling"])
        #expect(buttons.first { $0.id == "light.kitchen" } == AreaControlButton(
            control: nil, entityIds: ["light.kitchen"], state: "off", isActive: false
        ))
    }

    @Test func aGroupIsOnWhenAnyIsAndCoversGoTheirWay() {
        func states(_ values: [(String, String)]) -> [HAEntity] {
            values.compactMap { Fixtures.entity($0.0, $0.1) }
        }
        #expect(GroupEntities.state(of: []) == "unavailable")
        #expect(
            GroupEntities
                .state(of: states([("light.a", "unavailable"), ("light.b", "unavailable")])) == "unavailable"
        )
        #expect(GroupEntities.state(of: states([("light.a", "unavailable"), ("light.b", "unknown")])) == "unknown")
        #expect(GroupEntities.state(of: states([("light.a", "off"), ("light.b", "on")])) == "on")
        #expect(GroupEntities.state(of: states([("light.a", "off"), ("light.b", "unknown")])) == "off")
        #expect(GroupEntities.state(of: states([("cover.a", "open"), ("cover.b", "closing")])) == "closing")
        #expect(GroupEntities.state(of: states([("cover.a", "closed"), ("cover.b", "unknown")])) == "closed")

        #expect(GroupEntities.toggleService(for: states([("light.a", "on")]))?.service == "turn_off")
        #expect(GroupEntities.toggleService(for: states([("light.a", "off")]))?.service == "turn_on")
        #expect(GroupEntities.toggleService(for: states([("cover.a", "open")]))?.service == "close_cover")
        #expect(GroupEntities.toggleService(for: states([("cover.a", "closed")]))?.service == "open_cover")
        #expect(GroupEntities.toggleService(for: states([("cover.a", "opening")]))?.service == "stop_cover")
        #expect(GroupEntities.toggleService(for: states([("lock.a", "locked")]))?.service == "unlock")
        #expect(GroupEntities.toggleService(for: states([("lock.a", "unlocked")]))?.service == "unlock")
        #expect(GroupEntities.toggleService(for: [])?.service == nil)
        #expect(GroupEntities.toggleService(domain: "lock", isOn: false) == .lock)
        #expect(GroupEntities.toggleService(domain: "button", isOn: false) == .press)
        #expect(GroupEntities.toggleService(domain: "valve", isOn: true) == .openValve)
    }

    // MARK: - Bar gauge

    @Test func theBarFillsBetweenItsEndsInTheColourOfTheSegmentReached() throws {
        let sensor = try #require(Fixtures.entity("sensor.battery", "35", ["unit_of_measurement": "%"]))
        let segments = [
            HADashboardGaugeSegment(from: 50, color: "success"),
            HADashboardGaugeSegment(from: 0, color: "error"),
            HADashboardGaugeSegment(from: 20, color: "warning"),
        ]
        #expect(BarGauge.supports(sensor))
        let bar = try #require(BarGauge(sensor, min: nil, max: nil, segments: segments))
        #expect(bar.fraction == 0.35 && bar.colorName == "warning")
        let narrow = try #require(BarGauge(sensor, min: 30, max: 40, segments: []))
        #expect(narrow.fraction == 0.5 && narrow.colorName == nil)
        #expect(BarGauge(sensor, min: 40, max: 50, segments: [])?.fraction == 0)
        #expect(BarGauge(sensor, min: 0, max: 10, segments: [])?.fraction == 1)
        #expect(BarGauge(sensor, min: 10, max: 10, segments: []) == nil)
        let text = try #require(Fixtures.entity("sensor.battery", "unknown", ["unit_of_measurement": "%"]))
        #expect(BarGauge(text, min: nil, max: nil, segments: []) == nil)
        let total = try #require(Fixtures.entity("sensor.energy", "3", ["state_class": "total"]))
        let plain = try #require(Fixtures.entity("sensor.mode", "3"))
        let number = try #require(Fixtures.entity("number.level", "3", ["unit_of_measurement": "%"]))
        #expect(BarGauge.supports(total) && !BarGauge.supports(plain) && !BarGauge.supports(number))
    }
}
