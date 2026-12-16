import Foundation

/// The `logbook` card: what a set of entities did over the last hours. `LogbookCardConfig` in the
/// frontend.
public struct LovelaceLogbookCard: Equatable, Sendable {
    public let title: String?
    /// The entities the card follows: its `target`'s, or the older `entities` list.
    public let entities: [String]
    public let hoursToShow: Int

    public init(value: LovelaceValue) {
        self.title = value["title"]?.stringValue
        let target = value["target"]?["entity_id"]
        self.entities = target?.stringArrayValue ?? target?.stringValue.map { [$0] }
            ?? value["entities"]?.stringArrayValue ?? []
        self.hoursToShow = value["hours_to_show"]?.intValue ?? 24
    }
}
