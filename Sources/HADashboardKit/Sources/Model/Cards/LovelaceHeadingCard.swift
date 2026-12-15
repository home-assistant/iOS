import Foundation

/// A section heading: the frontend's `HeadingCardConfig`.
public struct LovelaceHeadingCard: Equatable, Sendable {
    public let heading: String?
    public let style: LovelaceHeadingStyle
    public let icon: String?
    public let tapAction: LovelaceAction?
    public let badges: [LovelaceHeadingBadge]

    public init(value: LovelaceValue) {
        self.heading = value["heading"]?.stringValue
        self.style = value["heading_style"]?.stringValue.map { LovelaceHeadingStyle(rawValue: $0) ?? .unknown }
            ?? .title
        self.icon = value["icon"]?.stringValue
        self.tapAction = LovelaceAction(value: value["tap_action"])
        // `entities` is the deprecated name for `badges`.
        self.badges = ((value["badges"] ?? value["entities"])?.arrayValue ?? []).enumerated().map { index, badge in
            LovelaceHeadingBadge(value: badge, index: index)
        }
    }
}
