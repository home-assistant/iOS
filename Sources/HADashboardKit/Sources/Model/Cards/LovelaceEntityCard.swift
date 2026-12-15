import Foundation

/// The `entity` card: one entity's state, or one of its attributes, in large type.
/// `EntityCardConfig` in the frontend.
public struct LovelaceEntityCard: Equatable, Sendable {
    public let entity: String
    public let name: LovelaceEntityContent?
    public let icon: String?
    public let color: String?
    /// The attribute shown in place of the state.
    public let attribute: String?
    public let unit: String?
    public let tapAction: LovelaceAction?

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = LovelaceEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.attribute = value["attribute"]?.stringValue
        self.unit = value["unit"]?.stringValue
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
