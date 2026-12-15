import Foundation

/// A list of entities, one per row: the frontend's `EntitiesCardConfig`.
public struct LovelaceEntitiesCard: Equatable, Sendable {
    public let title: String?
    public let rows: [LovelaceEntityRow]

    public init(value: LovelaceValue) {
        self.title = value["title"]?.stringValue
        self.rows = (value["entities"]?.arrayValue ?? []).enumerated().compactMap { index, row in
            LovelaceEntityRow(value: row, index: index)
        }
    }
}
