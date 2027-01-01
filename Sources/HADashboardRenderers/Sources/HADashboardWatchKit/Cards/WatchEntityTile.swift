#if os(watchOS)
import HADashboardKit
import HAVocabularyKit

/// What a tile about one entity is configured with, whichever type of card it comes from: on a watch the
/// cards that show one entity all become a tile, and the rest of what they offer is in its controls.
struct WatchEntityTile {
    let entity: String
    var name: HADashboardEntityContent?
    /// What the second line says. `nil` for what the entity's domain says by default.
    var state: HADashboardEntityContent?
    var icon: String?
    var color: String?
    var tapAction: HADashboardAction?
    var iconTapAction: HADashboardAction?

    /// The tile of a card about one entity, or `nil` for a card about something else.
    init?(_ content: HADashboardCardContent) {
        switch content {
        case let .tile(card):
            self.init(
                entity: card.entity,
                name: card.primary,
                state: card.secondary,
                icon: card.icon,
                color: card.color,
                tapAction: card.tapAction,
                iconTapAction: card.iconTapAction
            )
        case let .button(card):
            guard let entity = card.entity else {
                return nil
            }
            // A button toggles what it is about.
            self.init(
                entity: entity,
                name: card.name,
                icon: card.icon,
                color: card.color,
                tapAction: card.tapAction ?? .toggle
            )
        case let .entity(card):
            self.init(
                entity: card.entity,
                name: card.name,
                state: card.attribute.map { .parts([.attribute($0)]) },
                icon: card.icon,
                color: card.color,
                tapAction: card.tapAction
            )
        case let .gauge(card):
            self.init(
                entity: card.entity,
                name: card.name,
                state: card.attribute.map { .parts([.attribute($0)]) },
                color: card.color,
                tapAction: card.tapAction
            )
        case let .sensor(card):
            self.init(entity: card.entity, name: card.name, icon: card.icon, color: card.color)
        case let .light(card):
            self.init(entity: card.entity, name: card.name, icon: card.icon, tapAction: card.tapAction)
        case let .thermostat(card):
            self.init(entity: card.entity, name: card.name)
        case let .humidifier(card):
            self.init(entity: card.entity, name: card.name)
        case let .weatherForecast(card):
            self.init(
                entity: card.entity,
                name: card.name,
                state: .parts([.state(variant: nil), .attribute("temperature")]),
                tapAction: card.tapAction
            )
        case let .mediaControl(card):
            self.init(entity: card.entity, name: card.name)
        case let .pictureEntity(card):
            self.init(entity: card.entity, name: card.name, tapAction: card.tapAction)
        case let .alarmPanel(card):
            self.init(entity: card.entity)
        case let .plantStatus(card):
            self.init(entity: card.entity)
        case let .alert(card):
            self.init(entity: card.entity, tapAction: card.tapAction)
        default:
            return nil
        }
    }

    init(_ row: HADashboardEntityRow) {
        self.init(entity: row.entity, name: row.name, icon: row.icon, color: row.color, tapAction: row.tapAction)
    }

    init(
        entity: String,
        name: HADashboardEntityContent? = nil,
        state: HADashboardEntityContent? = nil,
        icon: String? = nil,
        color: String? = nil,
        tapAction: HADashboardAction? = nil,
        iconTapAction: HADashboardAction? = nil
    ) {
        self.entity = entity
        self.name = name
        self.state = state
        self.icon = icon
        self.color = color
        self.tapAction = tapAction
        self.iconTapAction = iconTapAction
    }

    /// What tapping the icon does, or `nil` when it is part of the tile: the frontend's own rule.
    func iconAction(domain: Domain?) -> HADashboardAction? {
        let action = iconTapAction ?? (domain.map { $0.togglesOnTap || $0.tileIconPresses } == true ? .toggle : nil)
        return action?.isActionable == true ? action : nil
    }
}
#endif
