import HADesignSystemKit
@testable import Shared
import SwiftUI
import Testing

/// What the watch's screen is for the entities that are controlled: what it shows, and what each of
/// its controls calls.
struct WatchEntityScreenBuilderControlsTests {
    private func screen(_ name: String) -> WatchEntityScreen {
        WatchEntitySample.named(name).screen
    }

    /// A colour's red, green and blue, as the palette's colours are made anew each time they are read.
    private func rgb(_ color: Color) -> [Int] {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [red, green, blue].map { Int(($0 * 255).rounded()) }
    }

    /// The screen's fill, or an empty one (and a failure) when the screen is of another kind.
    private func fillOf(_ name: String) -> WatchEntityFill {
        guard case let .fill(fill) = screen(name).content else {
            Issue.record("\(name) is not a fill")
            return .init(value: "")
        }
        return fill
    }

    private func command(_ action: WatchEntityAction?) -> WatchEntityCommand? {
        guard case let .call(command) = action else { return nil }
        return command
    }

    private func menu(_ action: WatchEntityAction?) -> WatchEntityMenu? {
        guard case let .menu(menu) = action else { return nil }
        return menu
    }

    // MARK: - Light

    @Test func aDimmableLightIsItsBrightness() throws {
        let screen = screen("light")
        let fill = fillOf("light")
        #expect(fill.value == "43")
        #expect(fill.unit == "%")
        #expect(abs(fill.level - 0.43) < 0.01)
        #expect(fill.swatch != nil)
        #expect(screen.level == WatchEntityLevel(
            kind: .brightness,
            value: screen.level?.value ?? 0,
            range: 0 ... 100,
            step: 1
        ))
        let toggle = command(screen.tap)
        #expect(toggle?.service == "toggle")
        #expect(toggle?.expectedState == "off")
    }

    @Test func aLightOffersTheFrontendsDefaultColors() throws {
        let colors = try #require(screen("light").colors)
        #expect(colors.presets.count == 8)
        #expect(colors.supportsWheel)
        #expect(colors.temperatureRange == 2000 ... 6500)
        #expect(colors.temperature == 3500)
        #expect(colors.presets.filter(\.isSelected).map(\.id) == [1])
        #expect(colors.presets[0].command.data == ["color_temp_kelvin": 2000])
        #expect(colors.presets[0].name == "\(L10n.Component.Light.colorTemperature) 2,000 K")
        #expect(colors.presets[4].name == "\(L10n.Component.Light.color) 1")
        #expect(colors.presets[4].command.data == ["rgb_color": [127, 172, 255]])
        #expect(abs((colors.hue ?? 0) - 32.0 / 360) < 0.001)
        #expect(colors.saturation == 0.46)
        // A light of colours only has no temperatures, and marks the colour it has.
        let colored = try #require(screen("light-full").colors)
        #expect(colored.presets.count == 4)
        #expect(colored.temperatureRange == nil)
        #expect(colored.presets.first?.isSelected == true)
        #expect(colored.hue == nil)
    }

    @Test func aLightThatOnlyTurnsOnIsAState() throws {
        let screen = screen("light-on-off")
        #expect(screen.level == nil)
        #expect(screen.colors == nil)
        #expect(fillOf("light-on-off").level == 1)
        #expect(fillOf("light-brightness-only").swatch == nil)
        #expect(fillOf("light-off").value == "Off")
        #expect(fillOf("light-off").swatch != nil)
        #expect(fillOf("light-stale").warning == L10n.Watch.EntityScreen.stale)
    }

    @Test func brightnessIsSentAsAPercentageAndZeroTurnsOff() {
        let builder = WatchEntitySample.named("light").builder
        let level = WatchEntityLevel(kind: .brightness, value: 43, range: 0 ... 100, step: 1)
        let dim = builder.command(for: level, value: 20)
        #expect(dim.service == "turn_on")
        #expect(dim.data == ["brightness_pct": 20])
        #expect(dim.expectedAttributes == ["brightness": 51])
        let off = builder.command(for: level, value: 0)
        #expect(off.service == "turn_off")
        #expect(off.expectedState == "off")
    }

    @Test func aWhiteLightsColorFollowsItsTemperature() {
        #expect(WatchEntityScreenBuilder.color(kelvin: 2000) != WatchEntityScreenBuilder.color(kelvin: 6500))
        #expect(WatchEntityScreenBuilder.color(kelvin: 1000) != WatchEntityScreenBuilder.color(kelvin: 7000))
    }

    // MARK: - Fan

    @Test func aFanIsItsSpeed() throws {
        let screen = screen("fan")
        #expect(fillOf("fan").value == "50")
        #expect(fillOf("fan").decoration == WatchEntityFill.Decoration.none)
        #expect(screen.level?.kind == .fanSpeed)
        let oscillate = command(screen.trailing?.action)
        #expect(oscillate?.service == "oscillate")
        #expect(oscillate?.data == ["oscillating": true])
        let presets = menu(menu(screen.top?.action)?.items.first?.action)
        #expect(presets?.items.map(\.id) == ["auto", "sleep"])
        #expect(presets?.items.first?.isSelected == true)
        #expect(command(presets?.items.last?.action)?.data == ["preset_mode": "sleep"])
    }

    @Test func aFanWithThreeSpeedsMovesInNamedSteps() throws {
        let fill = fillOf("fan-steps")
        #expect(fill.decoration == .steps(3))
        #expect(fill.value == FrontendStrings.uiCardFanSpeedMedium)
        #expect(fill.unit == nil)
        #expect(screen("fan-steps").trailing?.isOn == true)
        #expect(screen("fan-steps").top == nil)
        #expect(fillOf("fan-off").decoration == .steps(4))
        #expect(fillOf("fan-off").level == 0)
        #expect(screen("fan-on-off").level == nil)
        let builder = WatchEntitySample.named("fan").builder
        let command = builder.command(for: .init(kind: .fanSpeed, value: 50, range: 0 ... 100, step: 1), value: 0)
        #expect(command.data == ["percentage": 0])
        #expect(command.expectedState == "off")
    }

    // MARK: - Cover and valve

    @Test func aBlindComesDownFromTheTop() throws {
        let screen = screen("cover-blind")
        let fill = fillOf("cover-blind")
        #expect(fill.origin == .top)
        #expect(fill.decoration == .slats(gap: 12))
        #expect(abs(fill.level - 0.4) < 0.001)
        #expect(fill.value == "60")
        #expect(!fill.usesDarkText)
        #expect(screen.level == WatchEntityLevel(
            kind: .coverPosition,
            value: 60,
            range: 0 ... 100,
            step: 1,
            isInverted: true
        ))
        #expect(screen.top?.action == .alternate)
        #expect(screen.top?.isOn == false)
        #expect(command(screen.leading?.action)?.service == "open_cover")
        #expect(command(screen.center?.action)?.service == "stop_cover")
        #expect(command(screen.trailing?.action)?.service == "close_cover")
        #expect(screen.leading?.symbol == .system(.arrowUp))
    }

    @Test func tiltTakesOverTheScreen() throws {
        let screen = screen("cover-tilt")
        let fill = fillOf("cover-tilt")
        #expect(fill.value == "25")
        #expect(fill.label == FrontendStrings.uiCardCoverTiltPosition)
        #expect(fill.icon == nil)
        #expect(fill.origin == .bottom)
        #expect(screen.level?.kind == .coverTilt)
        #expect(screen.top?.isOn == true)
        #expect(command(screen.leading?.action)?.service == "open_cover_tilt")
        #expect(command(screen.center?.action)?.service == "stop_cover_tilt")
        #expect(command(screen.trailing?.action)?.service == "close_cover_tilt")
        let builder = WatchEntitySample.named("cover-tilt").builder
        let level = try #require(screen.level)
        #expect(builder.command(for: level, value: 40).data == ["tilt_position": 40])
    }

    @Test func coversSayTheirStateAtTheEnds() throws {
        #expect(fillOf("cover-shade-open").value == "Open")
        #expect(fillOf("cover-shade-open").level == 0)
        #expect(fillOf("cover-shutter-closed").level == 1)
        #expect(fillOf("cover-shutter-closed").decoration == .slats(gap: 18))
        #expect(fillOf("cover-curtain").origin == .sides)
        #expect(fillOf("cover-awning").origin == .side)
        #expect(screen("cover-curtain").leading?.symbol == .system(.arrowLeftAndRight))
        let builder = WatchEntitySample.named("cover-curtain").builder
        let level = try #require(screen("cover-curtain").level)
        let command = builder.command(for: level, value: 30)
        #expect(command.service == "set_cover_position")
        #expect(command.expectedAttributes == ["current_position": 30])
    }

    @Test func aCoverWithoutAPositionIsAState() throws {
        let closed = screen("cover-garage-closed")
        #expect(fillOf("cover-garage-closed").level == 0)
        #expect(command(closed.tap)?.service == "toggle")
        #expect(closed.center == nil)
        let opening = screen("cover-garage-opening")
        #expect(fillOf("cover-garage-opening").level == 0.5)
        #expect(fillOf("cover-garage-opening").origin == .top)
        #expect(opening.tap == nil)
        #expect(command(opening.center?.action)?.service == "stop_cover")
        #expect(fillOf("cover-gate-open").level == 1)
        #expect(screen("cover-gate-open").center == nil)
    }

    @Test func aValveFillsFromTheBottom() throws {
        let screen = screen("valve")
        #expect(fillOf("valve").origin == .bottom)
        #expect(fillOf("valve").level == 0.8)
        #expect(command(screen.leading?.action)?.service == "open_valve")
        #expect(command(screen.center?.action)?.service == "stop_valve")
        #expect(command(screen.trailing?.action)?.service == "close_valve")
        let builder = WatchEntitySample.named("valve").builder
        let valveLevel = try #require(screen.level)
        #expect(builder.command(for: valveLevel, value: 10).service == "set_valve_position")
        let plain = self.screen("valve-open")
        #expect(plain.level == nil)
        #expect(command(plain.tap)?.service == "toggle")
        #expect(fillOf("valve-open").level == 1)
    }

    // MARK: - Lock

    @Test func aLockedLockIsOnlyUnlockedByHolding() throws {
        let screen = screen("lock-locked")
        let fill = fillOf("lock-locked")
        #expect(screen.tap == nil)
        let unlock = command(screen.hold)
        #expect(unlock?.service == "unlock")
        #expect(unlock?.expectedState == "unlocking")
        #expect(fill.caption == L10n.Watch.EntityScreen.holdToUnlock)
        #expect(fill.holdColor != nil)
        #expect(fill.level == 1)
        #expect(screen.trailing == nil)
    }

    @Test func anUnlockedLockLocksOnATapAndAsksBeforeOpening() throws {
        let screen = screen("lock-unlocked")
        #expect(command(screen.tap)?.service == "lock")
        #expect(screen.hold == nil)
        guard case let .confirm(title, open) = screen.trailing?.action else {
            Issue.record("Opening the door asks first")
            return
        }
        #expect(title == L10n.Component.Lock.openDoorConfirm)
        #expect(open.service == "open")
        #expect(screen.trailing?.symbol == .icon(.doorOpenIcon))
    }

    @Test func aMovingLockShowsTheColorItIsLeaving() throws {
        let unlocking = fillOf("lock-unlocking")
        #expect(unlocking.level == 0.6)
        #expect(unlocking.base != .black)
        #expect(unlocking.caption == nil)
        #expect(fillOf("lock-locking").base != unlocking.base)
        #expect(screen("lock-unlocking").tap == nil)
        let jammed = screen("lock-jammed")
        #expect(command(jammed.leading?.action)?.service == "lock")
        #expect(command(jammed.trailing?.action)?.service == "unlock")
    }

    // MARK: - Climate

    @Test func aThermostatIsItsTarget() throws {
        let screen = screen("climate-heat")
        let fill = fillOf("climate-heat")
        #expect(fill.value == "21.5")
        #expect(fill.label == L10n.Climate.Control.TemperatureLow.title)
        #expect(fill.caption == "20.4°")
        #expect(fill.captionIcon == .thermometerIcon)
        #expect(fill.level == 1)
        #expect(screen.level == WatchEntityLevel(
            kind: .temperature,
            value: 21.5,
            range: 7 ... 35,
            step: 0.5,
            isDraggable: false
        ))
        #expect(command(screen.leading?.action)?.data == ["temperature": 21.0])
        #expect(command(screen.trailing?.action)?.data == ["temperature": 22.0])
        #expect(screen.center?.symbol == .system(.flameFill))
        let modes = menu(screen.center?.action)
        #expect(modes?.items.map(\.id) == ["off", "heat", "cool", "heat_cool"])
        #expect(command(modes?.items[2].action)?.expectedState == "cool")
        let more = menu(screen.top?.action)
        #expect(more?.items.map(\.title) == [
            L10n.Climate.Control.PresetMode.title, L10n.Climate.Control.FanMode.title,
            L10n.Climate.Control.SwingMode.title,
        ])
        #expect(more?.items.first?.value == ClimateControlState.displayName(forMode: "home"))
        // A unit that also swings sideways offers that too.
        let sideways = menu(self.screen("climate-cool").top?.action)?.items.last
        #expect(sideways?.title == L10n.Climate.Control.SwingHorizontalMode.title)
        #expect(command(menu(sideways?.action)?.items.first?.action)?.data == ["swing_horizontal_mode": "off"])
    }

    @Test func aThermostatThatKeepsARangeShowsOneEndAtATime() throws {
        let low = screen("climate-range-low")
        #expect(fillOf("climate-range-low").value == "20.0")
        #expect(fillOf("climate-range-low").label == L10n.Climate.Control.TemperatureLow.title)
        #expect(low.tap == .alternate)
        #expect(low.level?.kind == .temperatureLow)
        #expect(command(low.trailing?.action)?.data == ["target_temp_low": 20.5, "target_temp_high": 24.0])
        let high = screen("climate-range-high")
        #expect(fillOf("climate-range-high").value == "24.0")
        #expect(high.level?.kind == .temperatureHigh)
        #expect(command(high.leading?.action)?.data == ["target_temp_low": 20.0, "target_temp_high": 23.5])
        // Idle is grey, whatever the mode.
        #expect(rgb(fillOf("climate-range-low").color) == rgb(FrontendColors.greyColor.color))
        // The lower end never passes the upper one.
        let builder = WatchEntitySample.named("climate-range-low").builder
        let lowLevel = try #require(low.level)
        let highLevel = try #require(high.level)
        let crossed = builder.command(for: lowLevel, value: 26)
        #expect(crossed.data == ["target_temp_low": 26.0, "target_temp_high": 26.0])
        let under = builder.command(for: highLevel, value: 18)
        #expect(under.data == ["target_temp_low": 18.0, "target_temp_high": 18.0])
    }

    @Test func aThermostatThatIsOffOnlyOffersItsMode() throws {
        let screen = screen("climate-off")
        let fill = fillOf("climate-off")
        #expect(fill.level == 0)
        #expect(fill.value == ClimateHvacMode.localizedTitle(forMode: "off"))
        #expect(fill.caption == "19.6°")
        #expect(screen.leading == nil)
        #expect(screen.level == nil)
        #expect(screen.center?.symbol == .system(.power))
        // Without a target there is only the mode.
        let fan = self.screen("climate-fan-only")
        #expect(fan.leading == nil)
        #expect(fan.top == nil)
        #expect(fan.center?.symbol == .system(.wind))
        #expect(fillOf("climate-fan-only").label == nil)
        #expect(fillOf("climate-fan-only").captionIcon == nil)
        #expect(fillOf("climate-cool").value == "23")
    }

    @Test func everyModeHasItsSymbol() {
        #expect(WatchEntityScreenBuilder.symbol(forHvacMode: "cool") == .snowflake)
        #expect(WatchEntityScreenBuilder.symbol(forHvacMode: "heat_cool") == .arrowLeftArrowRight)
        #expect(WatchEntityScreenBuilder.symbol(forHvacMode: "auto") == .arrowLeftArrowRight)
        #expect(WatchEntityScreenBuilder.symbol(forHvacMode: "dry") == .dropFill)
        #expect(WatchEntityScreenBuilder.symbol(forHvacMode: "off") == .power)
    }

    @Test func aWaterHeaterIsItsTarget() throws {
        let screen = screen("water-heater")
        let fill = fillOf("water-heater")
        #expect(fill.value == "55")
        #expect(fill.caption == "48°")
        #expect(screen.level == WatchEntityLevel(
            kind: .temperature,
            value: 55,
            range: 30 ... 70,
            step: 1,
            isDraggable: false
        ))
        #expect(command(screen.trailing?.action)?.data == ["temperature": 56.0])
        let operations = menu(screen.center?.action)
        #expect(operations?.items.map(\.id) == ["eco", "electric", "off"])
        #expect(operations?.items[1].isSelected == true)
        #expect(command(operations?.items[0].action)?.data == ["operation_mode": "eco"])
        let off = self.screen("water-heater-off")
        #expect(off.level == nil)
        #expect(fillOf("water-heater-off").level == 0)
        #expect(fillOf("water-heater-off").captionIcon == nil)
    }

    @Test func aHumidifierIsItsTarget() throws {
        let screen = screen("humidifier")
        let fill = fillOf("humidifier")
        #expect(fill.value == "50")
        #expect(fill.level == 0.5)
        #expect(fill.caption == "41%")
        #expect(screen.level == WatchEntityLevel(kind: .humidity, value: 50, range: 30 ... 80, step: 1))
        #expect(command(screen.leading?.action)?.data == ["humidity": 49])
        #expect(command(screen.center?.action)?.service == "toggle")
        #expect(menu(screen.top?.action)?.items.map(\.id) == ["normal", "eco"])
        let off = self.screen("humidifier-off")
        #expect(off.level == nil)
        #expect(off.top == nil)
        #expect(off.center?.isOn == false)
    }
}
