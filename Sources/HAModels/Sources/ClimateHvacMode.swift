import Foundation

/// The climate domain's well-known `hvac_modes` values, mirroring Home Assistant core's `HVACMode`.
///
/// Integrations can only report these modes, but parse defensively: unknown raw values fall back to
/// a humanized version of the raw string (see `localizedTitle(forMode:)`).
public enum ClimateHvacMode: String, CaseIterable {
    case off
    case heat
    case cool
    case heatCool = "heat_cool"
    case auto
    case dry
    case fanOnly = "fan_only"
}
