import Foundation

/// The `glance` card: several entities side by side, each an icon between its name and state.
/// `GlanceCardConfig` in the frontend.
public struct LovelaceGlanceCard: Equatable, Sendable {
    public let title: String?
    public let entities: [LovelaceEntityRow]
    /// The types of the entries that are not an entity's and have no model, in order.
    public let unsupportedRowTypes: [String]
    public let showsName: Bool
    public let showsIcon: Bool
    public let showsState: Bool
    /// `nil` when the card does not say: as many as there are entities, up to five.
    public let columns: Int?

    public init(value: LovelaceValue) {
        self.title = value["title"]?.stringValue
        let entities = value["entities"]?.arrayValue ?? []
        self.entities = entities.enumerated().compactMap { index, row in
            LovelaceEntityRow(value: row, index: index)
        }
        self.unsupportedRowTypes = entities.compactMap { $0["type"]?.stringValue }
        self.showsName = value["show_name"]?.boolValue ?? true
        self.showsIcon = value["show_icon"]?.boolValue ?? true
        self.showsState = value["show_state"]?.boolValue ?? true
        self.columns = value["columns"]?.intValue
    }
}
