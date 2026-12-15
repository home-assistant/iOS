import Foundation

/// The `thermostat` card: a climate entity's dial. `ThermostatCardConfig` in the frontend.
public struct LovelaceThermostatCard: Equatable, Sendable {
    public let entity: String
    public let name: LovelaceEntityContent?
    /// Whether the large number is the measured temperature rather than the target.
    public let showsCurrentAsPrimary: Bool
    public let features: [LovelaceCardFeature]

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = LovelaceEntityContent(name: value["name"])
        self.showsCurrentAsPrimary = value["show_current_as_primary"]?.boolValue ?? false
        self.features = LovelaceCardFeature.list(from: value["features"])
    }
}
