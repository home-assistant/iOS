import Foundation
import HADesignSystemKit
import HAKit
import SwiftUI

extension WatchEntityScreenBuilder {
    func light() -> WatchEntityScreen {
        let capabilities = LightCapabilities(entity: entity)
        let colors = lightColors(capabilities)
        guard capabilities.supportsBrightness else {
            var fill = stateFill()
            fill.swatch = colors == nil ? nil : color(forState: Domain.State.on.rawValue)
            return WatchEntityScreen(content: .fill(fill), tap: toggleAction, colors: colors)
        }
        let brightness = isOn ? (capabilities.brightnessPercentage ?? 100) : 0
        let lit = color(forState: Domain.State.on.rawValue)
        let fill = WatchEntityFill(
            icon: icon,
            value: isOn ? format(brightness, fractionDigits: 0) : stateText,
            unit: isOn ? "%" : nil,
            warning: warning,
            level: brightness / 100,
            color: lit,
            usesDarkText: Self.usesDarkText(on: lit),
            swatch: colors == nil ? nil : lit
        )
        return WatchEntityScreen(
            content: .fill(fill),
            tap: toggleAction,
            level: .init(kind: .brightness, value: brightness, range: 0 ... 100, step: 1),
            colors: colors
        )
    }

    /// The presets the frontend offers a light that has no favourites of its own: four temperatures
    /// across its range, then four colours.
    private func lightColors(_ capabilities: LightCapabilities) -> WatchEntityColors? {
        guard capabilities.supportsColor || capabilities.supportsColorTemp else { return nil }
        var presets: [WatchEntityColors.Preset] = []
        let range = capabilities.minColorTempKelvin ... capabilities.maxColorTempKelvin
        if capabilities.supportsColorTemp {
            for index in 0 ..< 4 {
                let kelvin = (range.lowerBound + (range.upperBound - range.lowerBound) * Double(index) / 3).rounded()
                presets.append(.init(
                    id: presets.count,
                    name: "\(L10n.Component.Light.colorTemperature) \(format(kelvin, fractionDigits: 0)) K",
                    color: Self.color(kelvin: kelvin),
                    isSelected: isOn && capabilities.colorTempKelvin.map { abs($0 - kelvin) < 50 } == true,
                    command: WatchEntityColors.command(kelvin: kelvin)
                ))
            }
        }
        if capabilities.supportsColor {
            let current = attributes["rgb_color"] as? [Int]
            for (index, rgb) in Self.defaultColors.enumerated() {
                presets.append(.init(
                    id: presets.count,
                    name: "\(L10n.Component.Light.color) \(index + 1)",
                    color: Color(
                        .sRGB,
                        red: Double(rgb[0]) / 255,
                        green: Double(rgb[1]) / 255,
                        blue: Double(rgb[2]) / 255
                    ),
                    isSelected: isOn && current == rgb,
                    command: command(
                        .turnOn,
                        data: ["rgb_color": rgb],
                        expectedState: Domain.State.on.rawValue,
                        expectedAttributes: ["rgb_color": rgb]
                    )
                ))
            }
        }
        let hs = attributes["hs_color"] as? [Double]
        return WatchEntityColors(
            presets: presets,
            supportsWheel: capabilities.supportsColor,
            temperatureRange: capabilities.supportsColorTemp ? range : nil,
            temperature: capabilities.colorTempKelvin,
            hue: hs.flatMap { $0.count == 2 ? $0[0] / 360 : nil },
            saturation: hs.flatMap { $0.count == 2 ? $0[1] / 100 : nil }
        )
    }

    /// The frontend's default colours of a light: blue, purple, pink and red.
    static let defaultColors: [[Int]] = [[127, 172, 255], [215, 150, 255], [255, 158, 243], [255, 110, 84]]

    /// The colour of white light at a temperature, close enough to tell warm from cool on a button.
    static func color(kelvin: Double) -> Color {
        let temperature = min(max(kelvin, 1000), 40000) / 100
        let red = temperature <= 66 ? 255 : 329.698727446 * pow(temperature - 60, -0.1332047592)
        let green = temperature <= 66
            ? 99.4708025861 * log(temperature) - 161.1195681661
            : 288.1221695283 * pow(temperature - 60, -0.0755148492)
        let blue = temperature >= 66 ? 255 :
            (temperature <= 19 ? 0 : 138.5177312231 * log(temperature - 10) - 305.0447927307)
        func unit(_ value: Double) -> Double { min(max(value, 0), 255) / 255 }
        return Color(.sRGB, red: unit(red), green: unit(green), blue: unit(blue))
    }

    func fan() -> WatchEntityScreen {
        let capabilities = FanCapabilities(entity: entity)
        let active = color(forState: Domain.State.on.rawValue)
        let oscillating = (attributes["oscillating"] as? Bool) ?? false
        let trailing = FanFeature.oscillate.isSupported(by: features) ? button(
            .arrowLeftAndRight,
            FrontendStrings.uiCardFanOscillate,
            isOn: oscillating,
            call(.oscillate, data: ["oscillating": !oscillating], expectedAttributes: ["oscillating": !oscillating])
        ) : nil
        let presets = FanFeature.presetMode.isSupported(by: features) && !strings("preset_modes").isEmpty
            ? optionsMenu(
                title: FrontendStrings.uiCardClimatePreset,
                options: strings("preset_modes"),
                selected: string("preset_mode"),
                service: .setPresetMode,
                key: "preset_mode"
            ) : nil
        let top = moreButton([presets.map { settingItem($0) }])
        guard capabilities.supportsSpeedPercentage else {
            return WatchEntityScreen(content: .fill(stateFill()), top: top, trailing: trailing, tap: toggleAction)
        }
        let speed = isOn ? (capabilities.speedPercentage ?? 0) : 0
        let step = max(capabilities.percentageStep, 1)
        let count = Int((100 / step).rounded())
        // The frontend names the speeds of a fan that has two or three.
        let names = [
            2: [FrontendStrings.uiCardFanSpeedLow, FrontendStrings.uiCardFanSpeedHigh],
            3: [
                FrontendStrings.uiCardFanSpeedLow,
                FrontendStrings.uiCardFanSpeedMedium,
                FrontendStrings.uiCardFanSpeedHigh,
            ],
        ][count]
        let index = Int((speed / step).rounded()) - 1
        let speedName = names.flatMap { $0.indices.contains(index) ? $0[index] : nil }
        let fill = WatchEntityFill(
            icon: icon,
            value: isOn ? (speedName ?? format(speed, fractionDigits: 0)) : stateText,
            unit: isOn && speedName == nil ? "%" : nil,
            warning: warning,
            level: speed / 100,
            color: active,
            usesDarkText: Self.usesDarkText(on: active),
            // As in the frontend: a fan with four speeds or fewer moves in steps.
            decoration: count <= 4 ? .steps(count) : .none
        )
        return WatchEntityScreen(
            content: .fill(fill),
            top: top,
            trailing: trailing,
            tap: toggleAction,
            level: .init(kind: .fanSpeed, value: speed, range: 0 ... 100, step: step)
        )
    }
}
