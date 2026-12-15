import Foundation

/// What a `sections` view shows above its sections: a card, and where the view's badges go.
public struct LovelaceViewHeader: Equatable, Sendable {
    public let card: LovelaceCard?
    public let layout: LovelaceViewHeaderLayout
    public let badgesPosition: LovelaceBadgesPosition

    init(value: LovelaceValue) {
        self.card = value["card"].map { LovelaceCard(value: $0, index: 0) }
        self.layout = value["layout"]?.stringValue.map { LovelaceViewHeaderLayout(rawValue: $0) ?? .unknown }
            ?? .center
        self.badgesPosition = value["badges_position"]?.stringValue
            .map { LovelaceBadgesPosition(rawValue: $0) ?? .unknown } ?? .bottom
    }
}
