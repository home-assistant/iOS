import Foundation

/// The `toggle-group` card: one switch for several entities, on while any of them is.
/// `ToggleGroupCardConfig` in the frontend.
public struct LovelaceToggleGroupCard: Equatable, Sendable {
    public let entities: [String]
    public let color: String?

    public init(value: LovelaceValue) {
        self.entities = value["entities"]?.stringArrayValue ?? []
        self.color = value["color"]?.stringValue
    }
}
