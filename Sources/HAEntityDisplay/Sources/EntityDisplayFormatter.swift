import Foundation

/// How an entity reads: its state and attributes in words, as the Home Assistant frontend writes
/// them for the same user on the same server.
///
/// It holds what the frontend keeps in `hass` for this purpose: the user's language and formats,
/// the server's configuration, the translations and the entity registry. Its methods are the
/// frontend's `hass.formatEntityState`, `formatEntityAttributeValue` and `formatEntityAttributeName`,
/// and the content rules of its `state-display` element.
public struct EntityDisplayFormatter {
    /// The user's language and formatting preferences.
    public var locale: FrontendLocale
    /// The server's configuration.
    public var config: ServerConfiguration
    /// The translations.
    public var localization: FrontendLocalization
    /// The registry entry of an entity id, for its display precision and where its translations
    /// are. `nil` for an entity the registry does not have.
    public var entities: (String) -> EntityRegistryDisplayEntry?
    /// The name of the device, area or floor an entity belongs to, for the state contents that ask
    /// for one. Computing those names needs the device, area and floor registries, which this
    /// package does not read.
    public var entityName: (DisplayEntity, EntityNameType) -> String?
    /// The device: its locale, time zone and clock.
    public var host: HostEnvironment

    public init(
        locale: FrontendLocale,
        config: ServerConfiguration,
        localization: FrontendLocalization,
        entities: @escaping (String) -> EntityRegistryDisplayEntry? = { _ in nil },
        entityName: @escaping (DisplayEntity, EntityNameType) -> String? = { _, _ in nil },
        host: HostEnvironment = .current
    ) {
        self.locale = locale
        self.config = config
        self.localization = localization
        self.entities = entities
        self.entityName = entityName
        self.host = host
    }

    /// The state of an entity in words, the frontend's `formatEntityState`: `15.6 °C`, `Detected`,
    /// `January 1, 2020`.
    ///
    /// - Parameter state: A state to display instead of the entity's own, formatted as if it were.
    public func stateDisplay(_ entity: DisplayEntity, state: String? = nil) -> String {
        StateDisplay.computeStateDisplay(localization, entity, locale, config, entities, state, host: host)
    }

    /// The state of an entity in parts, the frontend's `formatEntityStateToParts`: the value, its
    /// unit, and what goes between them.
    public func stateParts(_ entity: DisplayEntity, state: String? = nil) -> [ValuePart] {
        StateDisplay.computeStateToParts(localization, entity, locale, config, entities, state, host: host)
    }

    /// The value of an attribute in words, the frontend's `formatEntityAttributeValue`.
    ///
    /// - Parameter value: A value to display instead of the entity's own. Pass `NSNull()` for
    ///   JavaScript's `null`.
    public func attributeValueDisplay(_ entity: DisplayEntity, attribute: String, value: Any? = nil) -> String {
        AttributeDisplay.computeAttributeValueDisplay(
            localization,
            entity,
            locale,
            config,
            entities,
            attribute,
            value,
            host: host
        )
    }

    /// The value of an attribute in parts, the frontend's `formatEntityAttributeValueToParts`.
    public func attributeValueParts(_ entity: DisplayEntity, attribute: String, value: Any? = nil) -> [ValuePart] {
        AttributeDisplay.computeAttributeValueToParts(
            localization,
            entity,
            locale,
            config,
            entities,
            attribute,
            value,
            host: host
        )
    }

    /// The name of an attribute as the user reads it, the frontend's `formatEntityAttributeName`.
    public func attributeNameDisplay(_ entity: DisplayEntity, attribute: String) -> String {
        AttributeDisplay.computeAttributeNameDisplay(localization, entity, entities, attribute)
    }

    /// The pieces of what a tile, badge or row says about an entity, in order. See
    /// ``StateContent/pieces(_:content:name:timeFormat:dashUnavailable:formatter:)``.
    public func stateContent(
        _ entity: DisplayEntity,
        content: [String]? = nil,
        name: String? = nil,
        timeFormat: TimestampRenderingFormat? = nil,
        dashUnavailable: Bool = false
    ) -> [StateContentPiece] {
        StateContent.pieces(
            entity,
            content: content,
            name: name,
            timeFormat: timeFormat,
            dashUnavailable: dashUnavailable,
            formatter: self
        )
    }

    /// The text of a piece as of the host's current time.
    public func text(for piece: StateContentPiece) -> String {
        switch piece {
        case let .text(text):
            return text
        case let .timestamp(timestamp):
            return TimestampDisplay.text(timestamp, localization, locale, config, host: host)
        case let .timerRemaining(timer):
            return timer.text(now: host.now())
        }
    }

    /// What a tile, badge or row says about an entity as one line, as of the host's current time:
    /// the pieces of ``stateContent(_:content:name:timeFormat:dashUnavailable:)`` joined with
    /// ``StateContent/separator``.
    public func stateContentText(
        _ entity: DisplayEntity,
        content: [String]? = nil,
        name: String? = nil,
        timeFormat: TimestampRenderingFormat? = nil,
        dashUnavailable: Bool = false
    ) -> String {
        stateContent(entity, content: content, name: name, timeFormat: timeFormat, dashUnavailable: dashUnavailable)
            .map(text(for:))
            .joined(separator: StateContent.separator)
    }
}
