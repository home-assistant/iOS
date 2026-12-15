import Foundation

/// A control a tile or area card shows under (or beside) its row: the frontend's
/// `LovelaceCardFeatureConfig`.
public struct LovelaceCardFeature: Equatable, Sendable, Identifiable {
    public let id: String
    public let kind: LovelaceCardFeatureKind
    /// The whole configuration, for the options a feature has of its own.
    public let raw: LovelaceValue

    /// A feature with no options of its own, by its `type`: `light-brightness`, `cover-open-close`…
    public init(type: String) {
        self.init(value: ["type": .string(type)], index: 0)
    }

    init(value: LovelaceValue, index: Int) {
        let type = value["type"]?.stringValue ?? ""
        self.id = "\(index):\(type)"
        self.kind = LovelaceCardFeatureKind(type: type)
        self.raw = value
    }

    static func list(from value: LovelaceValue?) -> [LovelaceCardFeature] {
        (value?.arrayValue ?? []).enumerated().map { index, feature in
            LovelaceCardFeature(value: feature, index: index)
        }
    }
}
