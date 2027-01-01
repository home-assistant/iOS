#if os(tvOS)
/// What a tile about one entity is configured with, whichever type of card it comes from: on a
/// television the cards that show one entity's state all become a tile, and the rest of what they
/// offer is in the entity's details.
struct TVEntityTile {
    let entity: String
    var name: HADashboardEntityContent?
    /// What the second line says. `nil` for what the entity's domain says by default.
    var state: HADashboardEntityContent?
    var icon: String?
    var color: String?
    var showsPicture = false
    var tapAction: HADashboardAction?
    var iconTapAction: HADashboardAction?
    /// Whether the card's icon is a place of its own to tap, which only a tile card's is.
    var hasIconAction = false

    init(
        entity: String,
        name: HADashboardEntityContent? = nil,
        state: HADashboardEntityContent? = nil,
        icon: String? = nil,
        color: String? = nil,
        tapAction: HADashboardAction? = nil
    ) {
        self.entity = entity
        self.name = name
        self.state = state
        self.icon = icon
        self.color = color
        self.tapAction = tapAction
    }

    init(_ card: HADashboardTileCard) {
        self.init(
            entity: card.entity,
            name: card.primary,
            state: card.secondary,
            icon: card.icon,
            color: card.color,
            tapAction: card.tapAction
        )
        self.iconTapAction = card.iconTapAction
        self.hasIconAction = true
        self.showsPicture = card.showsEntityPicture
    }

    init(_ card: HADashboardButtonCard, entity: String) {
        self.init(
            entity: entity,
            name: card.name,
            icon: card.icon,
            color: card.color,
            tapAction: card.tapAction
        )
    }

    init(_ card: HADashboardEntityCard) {
        self.init(
            entity: card.entity,
            name: card.name,
            state: card.attribute.map { .parts([.attribute($0)]) },
            icon: card.icon,
            color: card.color,
            tapAction: card.tapAction
        )
    }

    init(_ card: HADashboardSensorCard) {
        self.init(entity: card.entity, name: card.name, icon: card.icon, color: card.color)
    }

    init(_ card: HADashboardLightCard) {
        self.init(
            entity: card.entity,
            name: card.name,
            icon: card.icon,
            tapAction: card.tapAction
        )
    }

    init(_ card: HADashboardGaugeCard) {
        self.init(
            entity: card.entity,
            name: card.name,
            state: card.attribute.map { .parts([.attribute($0)]) },
            color: card.color,
            tapAction: card.tapAction
        )
    }

    init(_ card: HADashboardWeatherForecastCard) {
        self.init(
            entity: card.entity,
            name: card.name,
            state: .parts([.state(variant: nil), .attribute("temperature")]),
            tapAction: card.tapAction
        )
    }

    init(_ row: HADashboardEntityRow) {
        self.init(
            entity: row.entity,
            name: row.name,
            icon: row.icon,
            color: row.color,
            tapAction: row.tapAction
        )
        // The type of row that shows a state and has no switch for it.
        if row.type == Self.rowWithoutToggle {
            self.iconTapAction = HADashboardAction.none
        }
    }

    var domain: Domain? {
        Domain(rawValue: DashboardEntityState.domain(of: entity))
    }

    private static let rowWithoutToggle = "simple-entity"

    /// What selecting the tile does: what a tap on its icon does in the browser.
    ///
    /// A tile has two places to tap there: its icon, which acts, and the rest, which mostly opens the
    /// details. The remote has one button, so selecting is the icon's tap, and holding opens the
    /// details. An icon with nothing to do is part of the tile, and a tap on it is the tile's.
    func selectAction(domain: Domain?) -> HADashboardAction {
        let defaultIconAction: HADashboardAction? = domain?.actsWhenSelected == true ? .toggle : nil
        let candidates = hasIconAction
            ? [iconTapAction ?? defaultIconAction, tapAction]
            : [tapAction.flatMap { $0.opensDetails ? nil : $0 }, iconTapAction ?? defaultIconAction]
        return candidates.compactMap { $0 }.first(where: \.isActionable) ?? .moreInfo(entityId: nil)
    }
}
#endif
