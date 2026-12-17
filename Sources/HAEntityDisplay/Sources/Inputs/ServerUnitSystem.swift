import Foundation

/// The units the server is configured to use, `hass.config.unit_system`.
///
/// Attributes carry no unit of their own, so a temperature attribute is written with the server's
/// temperature unit and a weather attribute with the unit of its measure.
public struct ServerUnitSystem: Hashable, Sendable {
    /// The unit of each measure, keyed by the name the server gives the measure.
    public var units: [String: String]

    /// - Parameter units: `hass.config.unit_system` as the server sends it.
    public init(units: [String: String] = [:]) {
        self.units = units
    }

    /// A unit system that only knows its temperature unit, which is all most attributes need.
    public init(temperature: String) {
        self.init(units: [UnitSystemMeasure.temperature.rawValue: temperature])
    }

    /// The unit of a measure, or `nil` when the server did not send one.
    public subscript(measure: UnitSystemMeasure) -> String? {
        units[measure.rawValue]
    }

    /// The unit of a measure named by an attribute, which is how the frontend looks up the unit of
    /// a weather attribute it has no rule for.
    public subscript(measureNamed name: String) -> String? {
        units[name]
    }
}
