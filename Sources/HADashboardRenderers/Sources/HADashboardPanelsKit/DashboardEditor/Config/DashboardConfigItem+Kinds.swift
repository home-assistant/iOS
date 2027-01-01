import HADashboardRuntimeKit
import HADashboardUIKit

@MainActor
extension DashboardConfigItem {
    /// An entity named in a list, `nil` for what names none.
    private static func entity(_ value: HADashboardValue, key: String, context: DashboardContext) -> Self? {
        guard let entityId = value[key]?.stringValue ?? value.stringValue, !entityId.isEmpty else {
            return nil
        }
        return Self(
            title: context.entityName(entityId),
            subtitle: entityId,
            icon: context.presenter.icon(entityId: entityId, entity: context.states.entity(entityId))
        )
    }

    /// A row of a card: an entity, or one of the rows that show something else.
    static func row(_ value: HADashboardValue, kind: DashboardConfigFormKind, context: DashboardContext) -> Self {
        let words = context.strings.form.words
        if kind == .row, let type = value["type"]?.stringValue {
            let custom = "custom:"
            let name = type.hasPrefix(custom)
                ? String(type.dropFirst(custom.count)) : words.text("card.entities.entity_row.\(type)")
            return Self(title: name, subtitle: words.text("card.entities.edit_special_row"))
        }
        return entity(value, key: kind.bareKey, context: context)
            ?? Self(title: words.text("heading-badges.no_entity"), isProblem: true)
    }

    /// A badge of a heading (`hui-heading-badges-editor`).
    static func headingBadge(_ value: HADashboardValue, context: DashboardContext) -> Self {
        let words = context.strings.form.words
        let type = value["type"]?.stringValue ?? "entity"
        guard type == "entity" else {
            return Self(
                title: value["text"]?.stringValue ?? words.text("heading-badges.types.\(type).label"),
                subtitle: words.text("heading-badges.types.\(type).label"),
                icon: value["icon"]?.stringValue
                    .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .shapeIcon) }
            )
        }
        guard let entity = entity(value, key: "entity", context: context) else {
            return Self(title: words.text("heading-badges.no_entity"), isProblem: true)
        }
        if let entityId = entity.subtitle, context.states.entity(entityId) == nil {
            return Self(title: entityId, subtitle: words.text("heading-badges.entity_not_found"), isProblem: true)
        }
        return entity
    }

    /// Something on a picture (`hui-picture-elements-card-row-editor`).
    static func element(_ value: HADashboardValue, context: DashboardContext) -> Self {
        let words = context.strings.form.words
        func text(_ keys: String...) -> String? {
            keys.lazy.compactMap { value[$0]?.stringValue }.first { !$0.isEmpty }
        }
        guard let name = value["type"]?.stringValue else {
            return Self(title: words.text("ui.errors.config.no_type_provided"), isProblem: true)
        }
        let type = DashboardPictureElementType(type: name)
        let detail: String? = switch type {
        case .icon: text("title", "icon")
        case .stateBadge, .stateIcon, .stateLabel: text("title", "entity")
        case .actionButton, .serviceButton: text("title", "action", "service")
        case .image:
            text("title", "image") ?? value["image"]?["media_content_id"]?.stringValue ?? text("camera_image")
        case .conditional:
            text("title")
                ?? "\(value["elements"]?.arrayValue?.count ?? 0) \(words.text("card.picture-elements.elements"))"
        case .unknown: text("title")
        }
        return Self(
            title: type == .unknown ? name : words.text("card.picture-elements.element_types.\(name)"),
            subtitle: detail
        )
    }

    /// A card inside another one, by its type and what tells it from the next.
    static func card(_ value: HADashboardValue, context: DashboardContext) -> Self {
        let words = context.strings.form.words
        let name = DashboardCardCatalog.name(ofType: value["type"]?.stringValue, words: words)
        let detail = ["title", "heading", "name"].lazy.compactMap { value[$0]?.stringValue }.first { !$0.isEmpty }
        let entityId = value["entity"]?.stringValue
        return Self(
            title: name.isEmpty ? words.text("ui.errors.config.no_type_provided") : name,
            subtitle: detail ?? entityId.map(context.entityName),
            isProblem: false
        )
    }

    /// A feature of a card, which may have nothing to show for the card's entity.
    static func feature(
        _ value: HADashboardValue,
        entityId: String?,
        areaId: String?,
        context: DashboardContext
    ) -> Self {
        let words = context.strings.form.words
        let name = value["type"]?.stringValue ?? ""
        let type = DashboardCardFeatureType(type: name)
        guard type != .unknown else {
            return Self(title: name.replacingOccurrences(of: "custom:", with: ""))
        }
        let isSupported = type.isSupported(
            entity: entityId.flatMap(context.states.entity),
            hasArea: areaId.flatMap(context.hass.area) != nil
        )
        return Self(
            title: words.text("features.types.\(name).label"),
            subtitle: isSupported ? nil : words.text("features.not_compatible"),
            isProblem: !isSupported
        )
    }
}
