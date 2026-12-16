import Foundation

/// A list of entities, one per row: the frontend's `EntitiesCardConfig`.
public struct LovelaceEntitiesCard: Equatable, Sendable {
    public let title: String?
    public let rows: [LovelaceEntityRow]
    /// The types of the rows that are not an entity's (a divider, a button, a section) and have no
    /// model, in order.
    public let unknownRowTypes: [String]

    public init(value: LovelaceValue) {
        self.title = value["title"]?.stringValue
        let entities = value["entities"]?.arrayValue ?? []
        self.rows = entities.enumerated().compactMap { index, row in
            LovelaceEntityRow(value: row, index: index)
        }
        self.unknownRowTypes = entities.compactMap { $0["type"]?.stringValue }
    }
}
