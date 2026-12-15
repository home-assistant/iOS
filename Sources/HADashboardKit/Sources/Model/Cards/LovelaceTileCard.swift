import Foundation

/// A tile: the frontend's `TileCardConfig`.
///
/// The deprecated `name`, `hide_state` and `state_content` options are read into `primary` and
/// `secondary`, so a renderer only has those two to look at.
public struct LovelaceTileCard: Equatable, Sendable {
    public let entity: String
    /// The first line. `nil` is the entity's name.
    public let primary: LovelaceEntityContent?
    /// The second line. `nil` is the entity's state, in the way its domain usually reads.
    public let secondary: LovelaceEntityContent?
    public let icon: String?
    public let color: String?
    public let showsEntityPicture: Bool
    public let isVertical: Bool
    public let features: [LovelaceCardFeature]
    public let featuresPosition: LovelaceCardFeaturePosition
    public let tapAction: LovelaceAction?
    public let iconTapAction: LovelaceAction?

    public init(
        entity: String,
        primary: LovelaceEntityContent? = nil,
        secondary: LovelaceEntityContent? = nil,
        icon: String? = nil,
        color: String? = nil,
        showsEntityPicture: Bool = false,
        isVertical: Bool = false,
        features: [LovelaceCardFeature] = [],
        featuresPosition: LovelaceCardFeaturePosition = .bottom,
        tapAction: LovelaceAction? = nil,
        iconTapAction: LovelaceAction? = nil
    ) {
        self.entity = entity
        self.primary = primary
        self.secondary = secondary
        self.icon = icon
        self.color = color
        self.showsEntityPicture = showsEntityPicture
        self.isVertical = isVertical
        self.features = features
        self.featuresPosition = featuresPosition
        self.tapAction = tapAction
        self.iconTapAction = iconTapAction
    }

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.primary = LovelaceEntityContent(value: value["primary"]) ?? LovelaceEntityContent(name: value["name"])
        if let secondary = LovelaceEntityContent(value: value["secondary"]) {
            self.secondary = secondary
        } else if value["hide_state"]?.boolValue == true {
            self.secondary = .hidden
        } else {
            self.secondary = LovelaceEntityContent(stateContent: value["state_content"])
        }
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.showsEntityPicture = value["show_entity_picture"]?.boolValue ?? false
        self.isVertical = value["vertical"]?.boolValue ?? false
        self.features = LovelaceCardFeature.list(from: value["features"])
        self.featuresPosition = value["features_position"]?.stringValue
            .map { LovelaceCardFeaturePosition(rawValue: $0) ?? .unknown } ?? .bottom
        self.tapAction = LovelaceAction(value: value["tap_action"])
        self.iconTapAction = LovelaceAction(value: value["icon_tap_action"])
    }
}
