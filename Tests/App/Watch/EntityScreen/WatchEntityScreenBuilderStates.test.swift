import HADesignSystemKit
@testable import Shared
import SwiftUI
import Testing

/// What the watch's screen is for everything that is not a slider: machines, players, alarms,
/// sensors, helpers and the domains without a screen of their own.
struct WatchEntityScreenBuilderStatesTests {
    private func screen(_ name: String) -> WatchEntityScreen {
        WatchEntitySample.named(name).screen
    }

    /// A colour's red, green and blue, as the palette's colours are made anew each time they are read.
    private func rgb(_ color: Color) -> [Int] {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [red, green, blue].map { Int(($0 * 255).rounded()) }
    }

    /// The system separates a time from "AM" with a narrow space that is hard to type.
    private func plain(_ text: String?) -> String? {
        text?.replacingOccurrences(of: "\u{202F}", with: " ")
    }

    /// The screen's fill, or an empty one (and a failure) when the screen is of another kind.
    private func fillOf(_ name: String) -> WatchEntityFill {
        guard case let .fill(fill) = screen(name).content else {
            Issue.record("\(name) is not a fill")
            return .init(value: "")
        }
        return fill
    }

    private func bigButton(_ name: String) -> WatchEntityBigButton? {
        guard case let .button(button) = screen(name).content else { return nil }
        return button
    }

    private func chart(_ name: String) -> WatchEntityChart? {
        guard case let .chart(chart) = screen(name).content else { return nil }
        return chart
    }

    private func picture(_ name: String) -> WatchEntityPicture? {
        guard case let .picture(picture) = screen(name).content else { return nil }
        return picture
    }

    private func command(_ action: WatchEntityAction?) -> WatchEntityCommand? {
        guard case let .call(command) = action else { return nil }
        return command
    }

    private func menu(_ action: WatchEntityAction?) -> WatchEntityMenu? {
        guard case let .menu(menu) = action else { return nil }
        return menu
    }

    // MARK: - Toggles

    @Test func aSwitchIsItsStateAndATapChangesIt() {
        #expect(fillOf("switch").level == 1)
        #expect(command(screen("switch").tap)?.domain == "switch")
        #expect(command(screen("switch").tap)?.expectedState == "off")
        #expect(fillOf("outlet-off").level == 0)
        #expect(command(screen("outlet-off").tap)?.expectedState == "on")
        // A group has no actions of its own.
        #expect(command(screen("group").tap)?.domain == "homeassistant")
        #expect(command(screen("siren").tap)?.service == "toggle")
        #expect(command(screen("input-boolean").tap)?.domain == "input_boolean")
    }

    @Test func anAutomationCanBeRunFromItsCorner() {
        let screen = screen("automation")
        #expect(command(screen.tap)?.service == "toggle")
        #expect(command(screen.trailing?.action)?.service == "trigger")
        #expect(fillOf("automation").caption == "6h ago")
    }

    // MARK: - Machines

    @Test func aCleaningVacuumPauses() {
        let screen = screen("vacuum-cleaning")
        let button = bigButton("vacuum-cleaning")
        #expect(button?.symbol == .system(.pauseFill))
        #expect(command(button?.action)?.service == "pause")
        #expect(button?.caption == L10n.Vacuum.Control.battery("80%"))
        #expect(command(screen.leading?.action)?.service == "return_to_base")
        #expect(command(screen.trailing?.action)?.service == "stop")
        let more = menu(screen.top?.action)
        #expect(more?.items.map(\.id) == ["rooms", L10n.Vacuum.Control.FanSpeed.title, "locate"])
        #expect(more?.items.first?.action == .rooms)
        #expect(more?.items[1].value == ClimateControlState.displayName(forMode: "medium"))
        #expect(command(more?.items.last?.action)?.service == "locate")
    }

    @Test func aDockedVacuumOnlyStarts() {
        let screen = screen("vacuum-docked")
        let button = bigButton("vacuum-docked")
        #expect(button?.symbol == .system(.playFill))
        #expect(command(button?.action)?.service == "start")
        #expect(button?.color == WatchEntityScreenBuilder.restingColor)
        #expect(screen.leading == nil)
        #expect(screen.trailing == nil)
        #expect(screen.top == nil)
    }

    @Test func aMowerStartsPausesAndDocks() {
        #expect(command(bigButton("mower-mowing")?.action)?.service == "pause")
        #expect(command(screen("mower-mowing").leading?.action)?.service == "dock")
        #expect(bigButton("mower-mowing")?.caption == L10n.Vacuum.Control.battery("63%"))
        #expect(command(bigButton("mower-docked")?.action)?.service == "start_mowing")
        #expect(screen("mower-docked").leading == nil)
        #expect(bigButton("mower-docked")?.caption == nil)
    }

    @Test func whatIsOnlyPressedIsOneButton() {
        #expect(command(bigButton("button")?.action)?.service == "press")
        #expect(bigButton("button")?.title == FrontendStrings.uiCardButtonPress)
        #expect(bigButton("button")?.caption == "2d ago")
        #expect(command(bigButton("scene")?.action)?.service == "turn_on")
        #expect(bigButton("scene")?.caption == nil)
        #expect(command(bigButton("script")?.action)?.service == "turn_on")
        #expect(bigButton("script")?.symbol == .system(.playFill))
        #expect(bigButton("script")?.caption == "16h ago")
        #expect(bigButton("script-running")?.isRunning == true)
        #expect(command(bigButton("script-running")?.action)?.service == "turn_off")
    }

    // MARK: - Media

    @Test func aPlayerShowsWhatItPlays() {
        let screen = screen("media-speaker")
        let picture = picture("media-speaker")
        #expect(picture?.title == "Blue in Green")
        #expect(picture?.subtitle == "Miles Davis")
        #expect(abs((picture?.progress ?? 0) - 115.0 / 340) < 0.001)
        #expect(command(screen.leading?.action)?.service == "media_previous_track")
        #expect(command(screen.center?.action)?.service == "media_play_pause")
        #expect(command(screen.center?.action)?.expectedState == "paused")
        #expect(command(screen.trailing?.action)?.service == "media_next_track")
        // Only the crown moves the volume: the picture doesn't show it.
        #expect(screen.level == WatchEntityLevel(
            kind: .volume,
            value: 40,
            range: 0 ... 100,
            step: 1,
            isDraggable: false
        ))
        let more = menu(screen.top?.action)
        #expect(more?.items.map(\.id) == [FrontendStrings.uiCardMediaPlayerSoundMode, "shuffle", "off"])
        #expect(command(more?.items[1].action)?.data == ["shuffle": true])
        #expect(command(menu(more?.items[0].action)?.items.last?.action)?.data == ["sound_mode": "Movie"])
        let volume = WatchEntitySample.named("media-speaker").builder.command(
            for: .init(kind: .volume, value: 40, range: 0 ... 100, step: 1),
            value: 55
        )
        #expect(volume.data == ["volume_level": 0.55])
    }

    @Test func aPlayerThatCannotSkipOffersMuteAndPower() {
        let screen = screen("media-tv")
        #expect(picture("media-tv")?.subtitle == "Live TV")
        #expect(picture("media-tv")?.progress == nil)
        #expect(screen.leading?.isOn == true)
        #expect(command(screen.leading?.action)?.data == ["is_volume_muted": false])
        #expect(command(screen.trailing?.action)?.service == "turn_off")
        #expect(screen.top == nil)
        let off = self.screen("media-tv-off")
        #expect(command(off.tap)?.service == "turn_on")
        #expect(fillOf("media-tv-off").level == 0)
        // A player that reports nothing to show says what it is doing.
        #expect(picture("media-idle")?.title == WatchEntitySample.named("media-idle").builder.stateText)
        #expect(self.screen("media-idle").level == nil)
    }

    @Test func aReceiverIsItsVolume() {
        let screen = screen("media-receiver")
        #expect(fillOf("media-receiver").value == "42")
        #expect(fillOf("media-receiver").level == 0.42)
        #expect(screen.level?.isDraggable == true)
        #expect(command(screen.leading?.action)?.service == "turn_off")
        #expect(command(screen.trailing?.action)?.service == "volume_mute")
        #expect(menu(screen.top?.action)?.items.count == 1)
    }

    @Test func aCameraIsItsPicture() {
        #expect(picture("camera")?.path == "/api/camera_proxy/camera.driveway")
        #expect(picture("image")?.path == "/api/image_proxy/image.doorbell")
        #expect(screen("image").trailing?.action == .refresh)
    }

    /// The watch plays a camera's stream over its picture, which leaves nothing to refresh. An image
    /// entity and cover art stay still.
    @Test func onlyACamerasPictureIsLive() {
        #expect(picture("camera")?.isLive == true)
        #expect(screen("camera").trailing == nil)
        #expect(picture("image")?.isLive == false)
        #expect(picture("media-speaker")?.isLive == false)
    }

    // MARK: - Alarm

    @Test func aDisarmedAlarmOffersTheWaysToArmIt() {
        guard case let .tiles(tiles) = screen("alarm-disarmed").content else {
            Issue.record("A disarmed alarm is its modes")
            return
        }
        #expect(tiles.tiles.map(\.id) == [
            "armed_home",
            "armed_away",
            "armed_night",
            "armed_vacation",
            "armed_custom_bypass",
        ])
        #expect(command(tiles.tiles.first?.action)?.service == "alarm_arm_home")
        #expect(command(tiles.tiles.first?.action)?.expectedState == "arming")
        guard case let .tiles(coded) = screen("alarm-code-to-arm").content else {
            Issue.record("A disarmed alarm is its modes")
            return
        }
        #expect(coded.tiles.count == 2)
        #expect(coded.tiles.first?.action == .code(.init(
            domain: "alarm_control_panel",
            service: "alarm_arm_home",
            expectedState: "arming"
        )))
    }

    @Test func anArmedAlarmOffersDisarm() {
        let armed = fillOf("alarm-armed")
        #expect(armed.level == 1)
        #expect(armed.footer?.title == FrontendStrings.uiCardAlarmControlPanelDisarm)
        #expect(armed.footer?.action == .code(.init(
            domain: "alarm_control_panel",
            service: "alarm_disarm",
            expectedState: "disarmed"
        )))
        // Without a code it disarms at once.
        #expect(command(fillOf("alarm-triggered").footer?.action)?.service == "alarm_disarm")
        // A code that isn't only digits is typed with the system's input, hidden.
        #expect(fillOf("alarm-text-code").footer?.action == .text(
            current: "",
            key: "code",
            isSecret: true,
            .init(domain: "alarm_control_panel", service: "alarm_disarm", expectedState: "disarmed")
        ))
    }

    // MARK: - Sensors

    @Test func aMeasurementIsItsDay() {
        let chart = chart("sensor-temperature")
        #expect(chart?.value == "21.4")
        #expect(chart?.unit == "°C")
        #expect(chart?.series.count == 24)
        #expect(chart?.low == "18.2")
        #expect(chart?.high == "22.6")
        #expect(chart?.isTotal == false)
        #expect(chart?.span == WatchEntityScreenBuilder.hours(24, locale: WatchEntitySample.locale))
        // Until the history is read there is only the value.
        #expect(self.chart("sensor-power-no-history")?.series.isEmpty == true)
        #expect(self.chart("sensor-power-no-history")?.low == nil)
        #expect(self.chart("sensor-power-no-history")?.warning == L10n.Watch.EntityScreen.stale)
    }

    @Test func aTotalIsWhatWasUsedOverTheDay() {
        let chart = chart("sensor-energy")
        #expect(chart?.isTotal == true)
        #expect(chart?.value == "5.4")
        #expect(chart?.low == nil)
        #expect(chart?.series.count == 24)
    }

    @Test func aBatteryIsItsLevelInTheFrontendsColors() {
        #expect(fillOf("sensor-battery").level == 0.82)
        #expect(rgb(fillOf("sensor-battery").color) == rgb(FrontendColors.greenColor.color))
        #expect(rgb(fillOf("sensor-battery-medium").color) == rgb(FrontendColors.orangeColor.color))
        #expect(rgb(fillOf("sensor-battery-low").color) == rgb(FrontendColors.redColor.color))
        #expect(fillOf("sensor-battery").value == "82")
    }

    @Test func aWordIsShownAsAWord() {
        let stage = fillOf("sensor-enum")
        #expect(stage.level == 0)
        #expect(stage.timeline?.count == 2)
        #expect(fillOf("sensor-text").timeline == nil)
        #expect(fillOf("sensor-text").warning == L10n.Watch.EntityScreen.stale)
    }

    @Test func aBinarySensorIsItsStateWithItsDay() {
        let open = fillOf("binary-door-open")
        #expect(open.level == 1)
        #expect(open.timeline?.count == 3)
        #expect(open.caption == "2h ago")
        let closed = fillOf("binary-window-closed")
        #expect(closed.level == 0)
        #expect(closed.timeline?.count == 1)
        #expect(fillOf("binary-motion").timeline == nil)
        #expect(screen("binary-smoke").tap == nil)
    }

    // MARK: - Helpers

    @Test func aNumberIsItsPlaceInItsRange() {
        let screen = screen("number")
        #expect(fillOf("number").level == 0.45)
        #expect(fillOf("number").unit == "%")
        #expect(screen.level == WatchEntityLevel(kind: .number, value: 45, range: 0 ... 100, step: 5))
        #expect(command(screen.leading?.action)?.data == ["value": 40.0])
        #expect(command(screen.trailing?.action)?.expectedState == "50")
        #expect(self.screen("number-unknown").level == nil)
        #expect(WatchEntityScreenBuilder.plain(1.5) == "1.5")
    }

    @Test func aCounterCountsFromItsCorners() {
        let screen = screen("counter")
        #expect(fillOf("counter").value == "7")
        #expect(command(screen.leading?.action)?.service == "decrement")
        #expect(command(screen.center?.action)?.service == "reset")
        #expect(command(screen.trailing?.action)?.service == "increment")
    }

    @Test func aSelectIsItsOptions() {
        guard case let .menu(menu) = screen("select").content else {
            Issue.record("A select is a list")
            return
        }
        #expect(menu.title == "House mode")
        #expect(menu.items.map(\.title) == ["Home", "Away", "Guests"])
        #expect(menu.items.first?.isSelected == true)
        #expect(command(menu.items.last?.action)?.data == ["option": "Guests"])
    }

    @Test func aTextIsChangedWithTheSystemsInput() {
        #expect(screen("text").trailing?.action == .text(
            current: "Back at six",
            key: "value",
            isSecret: false,
            .init(domain: "input_text", service: "set_value")
        ))
        #expect(fillOf("text").value == "Back at six")
    }

    @Test func datesAndTimesShowTheirPartsAndOpenThePicker() throws {
        #expect(plain(fillOf("time").value) == "7:30 AM")
        guard case let .editDate(time) = screen("time").trailing?.action else {
            Issue.record("A time opens the picker")
            return
        }
        #expect(!time.hasDate)
        #expect(time.hasTime)
        #expect(fillOf("date").value == "Feb 14")
        #expect(plain(fillOf("datetime").value) == "8:00 PM")
        #expect(fillOf("datetime").caption == "Jan 2")
        #expect(screen("datetime-unknown").trailing == nil)
        // Before watchOS 10 there is no picker to open.
        var builder = WatchEntitySample.named("time").builder
        builder.canEditDates = false
        #expect(builder.screen().trailing == nil)
        let zone = WatchEntitySample.timeZone
        #expect(WatchEntityScreenBuilder.date(fromState: "2027-01-02T20:00:00+00:00", timeZone: zone) != nil)
        #expect(WatchEntityScreenBuilder.date(fromState: "soon", timeZone: zone) == nil)
    }

    @Test func aTimerRunsOutWithItsTime() {
        let active = fillOf("timer-active")
        #expect(active.value == "52:34")
        #expect(abs(active.level - 3154.0 / 3600) < 0.001)
        let screen = screen("timer-active")
        #expect(command(screen.leading?.action)?.service == "cancel")
        #expect(command(screen.center?.action)?.service == "pause")
        #expect(command(screen.trailing?.action)?.service == "finish")
        let paused = fillOf("timer-paused")
        #expect(paused.value == "1:05:00")
        #expect(abs(paused.level - 3900.0 / 7200) < 0.001)
        #expect(command(self.screen("timer-paused").center?.action)?.service == "start")
        #expect(self.screen("timer-paused").trailing == nil)
        #expect(fillOf("timer-idle").level == 0)
        #expect(fillOf("timer-idle").value == "30:00")
        #expect(self.screen("timer-idle").leading == nil)
        #expect(WatchEntityScreenBuilder.seconds(from: "soon") == nil)
    }

    // MARK: - The rest

    @Test func anUpdateOffersToInstall() {
        let available = fillOf("update-available")
        #expect(available.value == "2027.1.0")
        #expect(available.caption == "2026.12.4")
        #expect(command(available.footer?.action)?.service == "install")
        #expect(command(menu(screen("update-available").top?.action)?.items.first?.action)?.service == "skip")
        let installing = fillOf("update-installing")
        #expect(installing.value == "42")
        #expect(installing.level == 0.42)
        #expect(installing.label == FrontendStrings.uiCardUpdateInstalling)
        #expect(fillOf("update-installing-unknown").value == "2027.1.0")
        #expect(fillOf("update-installing-unknown").level == 1)
        #expect(fillOf("update-none").value == "2026.12.4")
        #expect(fillOf("update-none").footer == nil)
    }

    @Test func aPersonIsWhereTheyAre() {
        let home = fillOf("person-home")
        #expect(home.level == 1)
        #expect(home.initials == "A")
        #expect(home.timeline?.count == 2)
        #expect(fillOf("tracker-away").level == 0)
        #expect(fillOf("tracker-away").initials == nil)
    }

    @Test func theWeatherShowsTheNextFourHours() {
        guard case let .weather(weather) = screen("weather").content else {
            Issue.record("Weather has its own screen")
            return
        }
        #expect(weather.temperature == "12°")
        #expect(weather.hours.map(\.temperature) == ["11°", "10°", "9°", "8°"])
        #expect(weather.hours.map(\.icon) == [
            .weatherCloudyIcon,
            .weatherRainyIcon,
            .weatherNightIcon,
            .weatherSnowyIcon,
        ])
        #expect(plain(weather.hours.first?.time) == "3 PM")
        guard case let .weather(bare) = screen("weather-no-forecast").content else {
            Issue.record("Weather has its own screen")
            return
        }
        #expect(bare.hours.isEmpty)
        #expect(bare.temperature == "22°")
    }

    @Test func everyConditionHasAnIcon() {
        let conditions = [
            "clear-night", "cloudy", "exceptional", "fog", "hail", "lightning", "lightning-rainy", "pouring", "rainy",
            "snowy", "snowy-rainy", "sunny", "windy", "windy-variant", "partlycloudy",
        ]
        #expect(Set(conditions.map(WatchEntityScreenBuilder.weatherIcon)).count == conditions.count)
    }

    @Test func anEntityThatCannotBeReachedOffersNothing() {
        let screen = screen("unavailable")
        #expect(screen.isUnavailable)
        #expect(screen.tap == nil)
    }

    @Test func otherDomainsShowTheirStateInTheirColor() {
        #expect(fillOf("sun").level == 1)
        #expect(fillOf("event").level == 0)
        #expect(fillOf("event").value == "Ring")
        #expect(fillOf("event").caption == "12m ago")
        #expect(fillOf("event").icon == .doorbellIcon)
        #expect(fillOf("binary-door-open").icon == .doorOpenIcon)
        #expect(WatchEntityScreenBuilder.clock(59) == "0:59")
    }

    @Test func anEntityIsCalledWhatTheServerCallsIt() {
        let named = WatchEntitySample(
            name: "named",
            entityId: "light.desk",
            state: "on",
            attributes: ["friendly_name": "Desk lamp"]
        )
        #expect(named.builder.name == "Desk lamp")
        #expect(WatchEntitySample(name: "unnamed", entityId: "light.desk", state: "on").builder.name == "light.desk")
    }

    // MARK: - Text on a colour

    @Test func textIsDarkOnLightAndWarmColorsAndWhiteOnDeepOnes() {
        let dark: [FrontendColors] = [.amberColor, .cyanColor, .greenColor, .redColor, .orangeColor, .deepOrangeColor]
        let light: [FrontendColors] = [.purpleColor, .blueColor, .tealColor]
        for color in dark {
            #expect(WatchEntityScreenBuilder.usesDarkText(on: color.color), "\(color.rawValue)")
        }
        for color in light {
            #expect(!WatchEntityScreenBuilder.usesDarkText(on: color.color), "\(color.rawValue)")
        }
        #expect(WatchEntityScreenBuilder.usesDarkText(on: .white))
        #expect(!WatchEntityScreenBuilder.usesDarkText(on: .black))
    }
}
