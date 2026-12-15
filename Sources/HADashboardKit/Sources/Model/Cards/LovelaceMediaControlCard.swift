import Foundation

/// A media player with its transport controls: the frontend's `MediaControlCardConfig`.
public struct LovelaceMediaControlCard: Equatable, Sendable {
    public let entity: String
    public let name: LovelaceEntityContent?

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = LovelaceEntityContent(name: value["name"])
    }
}
