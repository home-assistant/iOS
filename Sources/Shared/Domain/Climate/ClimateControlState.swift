import Foundation
import HAKit

/// What the app adds to a climate entity's control state: reading it from an entity, and the
/// words it is summed up in.
public extension ClimateControlState {
    init(entity: HAEntity) {
        self.init(state: entity.state, attributes: entity.attributes.dictionary)
    }

    /// One-line summary for list rows: the localized mode plus the current temperature,
    /// e.g. "Heat · 21.5°".
    var stateSummary: String {
        // Unavailable/unknown aren't HVAC modes; use their existing localized titles on their own.
        if [Domain.State.unavailable.rawValue, Domain.State.unknown.rawValue].contains(hvacMode) {
            return FrontendStrings.getDefaultStateLocalizedTitle(state: hvacMode) ?? hvacMode.leadingCapitalized
        }
        var parts = [ClimateHvacMode.localizedTitle(forMode: hvacMode)]
        if let currentTemperature {
            parts.append(Self.formatTemperature(currentTemperature))
        }
        return parts.joined(separator: " · ")
    }
}
