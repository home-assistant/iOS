import Foundation

/// What a thermostat is doing right now, for the actions the app has words of its own for. The
/// rest of core's `HVACAction` values read as they are written.
enum ClimateHvacAction: String, CaseIterable {
    case idle
    case off
}
