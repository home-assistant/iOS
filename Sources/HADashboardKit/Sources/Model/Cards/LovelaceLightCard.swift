import Foundation

/// The `light` card: a light's icon, which toggles it, over its name. `LightCardConfig` in the
/// frontend.
public struct LovelaceLightCard: Equatable, Sendable {
    public let entity: String
    public let name: LovelaceEntityContent?
    public let icon: String?
    public let tapAction: LovelaceAction?

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = LovelaceEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
