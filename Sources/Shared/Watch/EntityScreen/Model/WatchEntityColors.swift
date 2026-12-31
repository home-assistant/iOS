import Foundation
import SwiftUI

/// The colours a light can be given from the watch: a few presets, the wheel and the temperature.
public struct WatchEntityColors: Equatable {
    public struct Preset: Equatable, Identifiable {
        public var id: Int
        /// What VoiceOver calls it: its temperature, or its place among the colours.
        public var name: String
        public var color: Color
        public var isSelected: Bool
        public var command: WatchEntityCommand

        public init(id: Int, name: String, color: Color, isSelected: Bool = false, command: WatchEntityCommand) {
            self.id = id
            self.name = name
            self.color = color
            self.isSelected = isSelected
            self.command = command
        }
    }

    public var presets: [Preset]
    /// Whether the light takes any colour, so the wheel is offered.
    public var supportsWheel: Bool
    /// The range of a light that takes a colour temperature, in kelvin.
    public var temperatureRange: ClosedRange<Double>?
    public var temperature: Double?
    /// The light's colour now, as hue and saturation, for the wheel's handle.
    public var hue: Double?
    public var saturation: Double?

    public init(
        presets: [Preset],
        supportsWheel: Bool,
        temperatureRange: ClosedRange<Double>? = nil,
        temperature: Double? = nil,
        hue: Double? = nil,
        saturation: Double? = nil
    ) {
        self.presets = presets
        self.supportsWheel = supportsWheel
        self.temperatureRange = temperatureRange
        self.temperature = temperature
        self.hue = hue
        self.saturation = saturation
    }

    /// The call that gives the light a colour picked on the wheel.
    public static func command(hue: Double, saturation: Double) -> WatchEntityCommand {
        let values: [AnyHashable] = [(hue * 360).rounded(), (saturation * 100).rounded()]
        return WatchEntityCommand(
            domain: Domain.light.rawValue,
            service: Service.turnOn.rawValue,
            data: ["hs_color": values],
            expectedState: Domain.State.on.rawValue,
            expectedAttributes: ["hs_color": values, "color_mode": "hs"]
        )
    }

    /// The call that gives the light a colour temperature.
    public static func command(kelvin: Double) -> WatchEntityCommand {
        let value = Int(kelvin.rounded())
        return WatchEntityCommand(
            domain: Domain.light.rawValue,
            service: Service.turnOn.rawValue,
            data: ["color_temp_kelvin": value],
            expectedState: Domain.State.on.rawValue,
            expectedAttributes: ["color_temp_kelvin": value, "color_mode": "color_temp"]
        )
    }
}
