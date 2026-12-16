import Foundation

public extension LovelaceCard {
    /// What this card holds that has no model, itself included.
    ///
    /// A card type with no model is named by its type. A card that has one but uses a part of it
    /// that does not (a feature, a kind of row) is named `card:part`. It says what the parser
    /// did not read into the typed model, not what a renderer can draw: that is the renderer's to
    /// know. The raw configuration of each is still there, in ``raw``.
    var unknownTypes: [String] {
        switch content {
        case .unknown:
            return [type]
        case let .conditional(conditional):
            return conditional.card.unknownTypes
        case let .verticalStack(stack), let .horizontalStack(stack), let .grid(stack):
            return stack.cards.flatMap(\.unknownTypes)
        case let .tile(tile):
            return unknown(tile.features)
        case let .area(area):
            return unknown(area.features)
        case let .thermostat(thermostat):
            return unknown(thermostat.features)
        case let .entities(entities):
            return entities.unknownRowTypes.map { "\(type):\($0)" }
        case let .glance(glance):
            return glance.unknownRowTypes.map { "\(type):\($0)" }
        default:
            return []
        }
    }

    private func unknown(_ features: [LovelaceCardFeature]) -> [String] {
        features.compactMap { feature in
            if case let .unknown(featureType) = feature.kind {
                return "\(type):\(featureType)"
            }
            return nil
        }
    }
}
