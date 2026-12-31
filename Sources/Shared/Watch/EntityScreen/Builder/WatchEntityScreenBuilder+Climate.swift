import Foundation
import HADesignSystemKit
import HAKit
import SFSafeSymbols
import SwiftUI

extension WatchEntityScreenBuilder {
    func climate() -> WatchEntityScreen {
        let control = ClimateControlState(entity: entity)
        let modes = control.supportsHvacModes ? WatchEntityMenu(
            title: L10n.Climate.Control.Mode.title,
            items: control.hvacModes.map { mode in
                .init(
                    id: mode,
                    title: ClimateHvacMode.localizedTitle(forMode: mode),
                    isSelected: mode == control.hvacMode,
                    action: call(.setHvacMode, data: ["hvac_mode": mode], expectedState: mode)
                )
            }
        ) : nil
        let center = modes.map { button(Self.symbol(forHvacMode: control.hvacMode), $0.title, .menu($0)) }
        let top = moreButton([
            control.supportsPresetMode ? settingItem(optionsMenu(
                title: L10n.Climate.Control.PresetMode.title, options: control.presetModes,
                selected: control.presetMode, service: .setPresetMode, key: "preset_mode"
            ), icon: .homeIcon) : nil,
            control.supportsFanMode ? settingItem(optionsMenu(
                title: L10n.Climate.Control.FanMode.title, options: control.fanModes,
                selected: control.fanMode, service: .setFanMode, key: "fan_mode"
            ), icon: .fanIcon) : nil,
            control.supportsSwingMode ? settingItem(optionsMenu(
                title: L10n.Climate.Control.SwingMode.title, options: control.swingModes,
                selected: control.swingMode, service: .setSwingMode, key: "swing_mode"
            ), icon: .arrowUpDownIcon) : nil,
            control.supportsSwingHorizontalMode ? settingItem(optionsMenu(
                title: L10n.Climate.Control.SwingHorizontalMode.title, options: control.swingHorizontalModes,
                selected: control.swingHorizontalMode, service: .setSwingHorizontalMode, key: "swing_horizontal_mode"
            ), icon: .arrowLeftRightIcon) : nil,
        ])
        let current = control.currentTemperature.map { format($0) + "°" }
        guard control.hvacMode != Domain.State.off.rawValue else {
            var fill = stateFill(
                value: ClimateHvacMode.localizedTitle(forMode: control.hvacMode),
                caption: current,
                active: false
            )
            fill.captionIcon = current == nil ? nil : .thermometerIcon
            return WatchEntityScreen(content: .fill(fill), top: top, center: center)
        }
        // Grey while it does nothing, the mode's colour while it works.
        let idle = control.hvacAction == "idle" || control.hvacAction == Domain.State.off.rawValue
        let tint = idle ? FrontendColors.greyColor.color : color
        // "Heat to" and "Cool to" where the target is one of them; the mode's name otherwise.
        let targetLabels = [
            "heat": L10n.Climate.Control.TemperatureLow.title,
            "cool": L10n.Climate.Control.TemperatureHigh.title,
        ]
        var fill = WatchEntityFill(
            label: targetLabels[control.hvacMode] ?? ClimateHvacMode.localizedTitle(forMode: control.hvacMode),
            value: stateText,
            caption: current,
            captionIcon: current == nil ? nil : .thermometerIcon,
            warning: warning,
            level: 1,
            color: tint,
            usesDarkText: Self.usesDarkText(on: tint)
        )
        var screen = WatchEntityScreen(content: .fill(fill), top: top, center: center)
        let range = control.minTemperature ... control.maxTemperature
        let step = control.temperatureStep
        func target(_ kind: WatchEntityLevel.Kind, _ value: Double) {
            let level = WatchEntityLevel(kind: kind, value: value, range: range, step: step, isDraggable: false)
            fill.value = temperature(value, step: step)
            screen.level = level
            screen.leading = stepButton(.minus, L10n.Climate.Control.Temperature.decrease, level, by: -1)
            screen.trailing = stepButton(.plus, L10n.Climate.Control.Temperature.increase, level, by: 1)
        }
        if control.supportsTargetTemperatureRange, let low = control.targetTemperatureLow,
           let high = control.targetTemperatureHigh {
            // One of the two at a time, as large as any other number: a tap moves to the other.
            fill.label = isAlternate ? L10n.Climate.Control.TemperatureHigh.title : L10n.Climate.Control.TemperatureLow
                .title
            target(isAlternate ? .temperatureHigh : .temperatureLow, isAlternate ? high : low)
            screen.tap = .alternate
        } else if control.supportsTargetTemperature, let value = control.targetTemperature {
            target(.temperature, value)
        } else {
            fill.label = nil
            fill.icon = icon
        }
        screen.content = .fill(fill)
        return screen
    }

    /// The call that sets what the crown or a drag moved to a new value.
    public func command(for level: WatchEntityLevel, value: Double) -> WatchEntityCommand {
        let whole = Int(value.rounded())
        switch level.kind {
        case .brightness:
            guard whole > 0 else { return command(.turnOff, expectedState: Domain.State.off.rawValue) }
            return command(
                .turnOn,
                data: ["brightness_pct": whole],
                expectedState: Domain.State.on.rawValue,
                expectedAttributes: ["brightness": Int((value * 2.55).rounded())]
            )
        case .fanSpeed:
            return command(
                .setPercentage,
                data: ["percentage": whole],
                expectedState: whole > 0 ? Domain.State.on.rawValue : Domain.State.off.rawValue,
                expectedAttributes: ["percentage": whole]
            )
        case .coverPosition:
            return command(
                .setCoverPosition,
                data: ["position": whole],
                expectedAttributes: ["current_position": whole]
            )
        case .coverTilt:
            return command(
                .setCoverTiltPosition,
                data: ["tilt_position": whole],
                expectedAttributes: ["current_tilt_position": whole]
            )
        case .valvePosition:
            return command(
                .setValvePosition,
                data: ["position": whole],
                expectedAttributes: ["current_position": whole]
            )
        case .humidity:
            return command(.setHumidity, data: ["humidity": whole], expectedAttributes: ["humidity": whole])
        case .volume:
            return command(
                .volumeSet,
                data: ["volume_level": value / 100],
                expectedAttributes: ["volume_level": value / 100]
            )
        case .number:
            return command(.setValue, data: ["value": value], expectedState: Self.plain(value))
        case .temperature:
            return command(.setTemperature, data: ["temperature": value], expectedAttributes: ["temperature": value])
        case .temperatureLow, .temperatureHigh:
            let isLow = level.kind == .temperatureLow
            // The server wants both ends, and never the lower one above the upper one.
            let low = isLow ? value : min(double("target_temp_low") ?? value, value)
            let high = isLow ? max(double("target_temp_high") ?? value, value) : value
            return command(
                .setTemperature,
                data: ["target_temp_low": low, "target_temp_high": high],
                expectedAttributes: ["target_temp_low": low, "target_temp_high": high]
            )
        }
    }

    /// A number as a state holds it: without decimals when it has none.
    static func plain(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(value)) : String(value)
    }

    func stepButton(
        _ symbol: SFSymbol,
        _ title: String,
        _ level: WatchEntityLevel,
        by steps: Double
    ) -> WatchEntityButton {
        let value = level.value(steppedBy: steps)
        return button(symbol, title, isEnabled: value != level.value, .call(command(for: level, value: value)))
    }

    static func symbol(forHvacMode mode: String) -> SFSymbol {
        switch mode {
        case "heat": return .flameFill
        case "cool": return .snowflake
        case "heat_cool", "auto": return .arrowLeftArrowRight
        case "dry": return .dropFill
        case "fan_only": return .wind
        default: return .power
        }
    }

    func waterHeater() -> WatchEntityScreen {
        let operations = WaterHeaterFeature.operationMode.isSupported(by: features) ? WatchEntityMenu(
            title: L10n.Climate.Control.Mode.title,
            items: strings("operation_list").map { mode in
                .init(
                    id: mode,
                    title: stateName(mode),
                    isSelected: mode == state,
                    action: call(.setOperationMode, data: ["operation_mode": mode], expectedState: mode)
                )
            }
        ) : nil
        let center = operations.map { button(.boltFill, $0.title, .menu($0)) }
        let current = double("current_temperature").map { format($0) + "°" }
        var fill = stateFill(caption: current, active: state != Domain.State.off.rawValue)
        fill.captionIcon = current == nil ? nil : .thermometerIcon
        var screen = WatchEntityScreen(content: .fill(fill), center: center)
        if WaterHeaterFeature.targetTemperature.isSupported(by: features), let target = double("temperature"),
           state != Domain.State.off.rawValue {
            let step = double("target_temp_step") ?? 1
            let level = WatchEntityLevel(
                kind: .temperature,
                value: target,
                range: (double("min_temp") ?? 30) ... (double("max_temp") ?? 70),
                step: step,
                isDraggable: false
            )
            fill.icon = nil
            fill.label = stateText
            fill.value = temperature(target, step: step)
            screen.level = level
            screen.leading = stepButton(.minus, L10n.Climate.Control.Temperature.decrease, level, by: -1)
            screen.trailing = stepButton(.plus, L10n.Climate.Control.Temperature.increase, level, by: 1)
            screen.content = .fill(fill)
        }
        return screen
    }

    func humidifier() -> WatchEntityScreen {
        let power = button(.power, L10n.Component.StateToggle.toggle, isOn: isOn, toggleAction)
        let modes = HumidifierFeature.modes.isSupported(by: features) && !strings("available_modes").isEmpty
            ? optionsMenu(
                title: L10n.Climate.Control.Mode.title,
                options: strings("available_modes"),
                selected: string("mode"),
                service: .setMode,
                key: "mode"
            ) : nil
        let top = modes.map { button(.ellipsis, $0.title, .menu($0)) }
        guard isOn, let target = double("humidity") else {
            return WatchEntityScreen(content: .fill(stateFill()), top: top, center: power)
        }
        let level = WatchEntityLevel(
            kind: .humidity,
            value: target,
            range: (double("min_humidity") ?? 0) ... (double("max_humidity") ?? 100),
            step: 1
        )
        let current = double("current_humidity").map { format($0, fractionDigits: 0) + "%" }
        let fill = WatchEntityFill(
            icon: icon,
            value: format(target, fractionDigits: 0),
            unit: "%",
            caption: current,
            captionIcon: current == nil ? nil : .waterPercentIcon,
            warning: warning,
            level: target / 100,
            color: color,
            usesDarkText: Self.usesDarkText(on: color)
        )
        return WatchEntityScreen(
            content: .fill(fill),
            top: top,
            leading: stepButton(.minus, L10n.Climate.Control.Humidity.decrease, level, by: -1),
            center: power,
            trailing: stepButton(.plus, L10n.Climate.Control.Humidity.increase, level, by: 1),
            level: level
        )
    }
}
