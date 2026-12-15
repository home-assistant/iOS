import Foundation

public extension LovelaceCard {
    /// What this card holds that has no model, itself included: what a renderer built on this
    /// package cannot draw as the frontend would.
    ///
    /// A card type with no model is named by its type. A card that has one but uses a part of it
    /// that does not (a feature, a kind of row) is named `card:part`, so that a renderer can tell a
    /// card it would draw whole from one it would draw with something missing.
    var unsupportedTypes: [String] {
        switch content {
        case .unsupported:
            return [type]
        case let .conditional(conditional):
            return conditional.card.unsupportedTypes
        case let .verticalStack(stack), let .horizontalStack(stack), let .grid(stack):
            return stack.cards.flatMap(\.unsupportedTypes)
        case let .tile(tile):
            return unsupported(tile.features)
        case let .area(area):
            return unsupported(area.features)
        case let .thermostat(thermostat):
            return unsupported(thermostat.features)
        case let .entities(entities):
            return entities.unsupportedRowTypes.map { "\(type):\($0)" }
        case let .glance(glance):
            return glance.unsupportedRowTypes.map { "\(type):\($0)" }
        case let .clock(clock):
            return clock.isAnalog ? ["\(type):analog"] : []
        case let .weatherForecast(weather):
            return weather.showsCurrent ? [] : ["\(type):forecast-only"]
        default:
            return []
        }
    }

    private func unsupported(_ features: [LovelaceCardFeature]) -> [String] {
        features.compactMap { feature in
            if case let .unsupported(featureType) = feature.kind {
                return "\(type):\(featureType)"
            }
            return nil
        }
    }
}
