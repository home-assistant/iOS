import Foundation

/// A port of the rules of the frontend's `state-display` element
/// (`src/state-display/state-display.ts`): what a tile, badge or row says about an entity, as an
/// ordered list of pieces instead of a rendered element.
public enum StateContent {
    /// What separates the pieces on screen, the frontend's `STRINGS_SEPARATOR_DOT`.
    public static let separator = " · "

    /// What an unavailable or unknown state reads as when the caller asks for a dash.
    public static let unavailableDash = "—"

    /// What is shown for a domain when the dashboard does not say, the frontend's
    /// `DEFAULT_STATE_CONTENT_DOMAINS`. Any other domain shows its state.
    public static let defaultContentDomains: [EntityDomain: [String]] = [
        .climate: [StateContentKey.state.rawValue, EntityAttributeName.currentTemperature.rawValue],
        .cover: [StateContentKey.state.rawValue, EntityAttributeName.currentPosition.rawValue],
        .fan: [EntityAttributeName.percentage.rawValue],
        .humidifier: [StateContentKey.state.rawValue, EntityAttributeName.currentHumidity.rawValue],
        .light: [EntityAttributeName.brightness.rawValue],
        .timer: [StateContentKey.remainingTime.rawValue],
        .update: [StateContentKey.installStatus.rawValue],
        .valve: [StateContentKey.state.rawValue, EntityAttributeName.currentPosition.rawValue],
    ]

    /// Attributes that are not shown when their value is 0, the frontend's
    /// `HIDDEN_ZERO_ATTRIBUTES_DOMAINS`: a closed cover does not also say 0%, nor a light that is
    /// off.
    public static let hiddenZeroAttributesDomains: [EntityDomain: [EntityAttributeName]] = [
        .valve: [.currentPosition],
        .cover: [.currentPosition],
        .fan: [.percentage],
        .light: [.brightness],
    ]

    /// Contents that only mean something for one domain, the frontend's
    /// `STATE_DISPLAY_SPECIAL_CONTENT_DOMAINS`.
    public static let specialContentDomains: [EntityDomain: [StateContentKey]] = [
        .timer: [.remainingTime],
        .update: [.installStatus],
    ]

    /// Attributes that hold a moment in time and are shown as one, the frontend's
    /// `TIMESTAMP_DOMAIN_CONTENTS`, each with the format it is shown in when the dashboard names
    /// none. `nil` is the default, a relative time.
    public static let timestampDomainContents: [EntityDomain: [EntityAttributeName: TimestampRenderingType?]] = [
        .calendar: [.startTime: nil, .endTime: nil],
        .inputDatetime: [.timestamp: nil],
        .sun: [
            .nextDawn: nil,
            .nextDusk: nil,
            .nextMidnight: nil,
            .nextNoon: nil,
            .nextRising: nil,
            .nextSetting: nil,
        ],
        .timer: [.finishesAt: .datetime],
    ]

    /// The content shown for an entity when the dashboard does not say.
    public static func defaultContent(domain: String) -> [String] {
        EntityDomain(rawValue: domain).flatMap { defaultContentDomains[$0] } ?? [StateContentKey.state.rawValue]
    }

    /// The content with the spellings of older dashboards (`last-changed`, `last-updated`)
    /// replaced by today's.
    public static func normalizeContent(_ content: [String]) -> [String] {
        content.map { item in
            switch StateContentKey(rawValue: item) {
            case .lastUpdatedLegacy: return StateContentKey.lastUpdated.rawValue
            case .lastChangedLegacy: return StateContentKey.lastChanged.rawValue
            default: return item
            }
        }
    }

    /// Whether a content shows a moment in time, the frontend's `stateContentHasTimestamp`. Cards
    /// use it to know that what they show changes as time passes.
    ///
    /// - Parameters:
    ///   - entityId: The id of the entity.
    ///   - attributes: The attributes of the entity, read for a sensor's device class.
    ///   - content: The content of the dashboard, or `nil` for the default.
    public static func stateContentHasTimestamp(
        entityId: String?,
        attributes: [String: Any]?,
        content: [String]?
    ) -> Bool {
        let contentArray = content ?? []
        // An empty list is still a content: it then shows no timestamp, whatever the entity is.
        let hasContent = content != nil
        if hasContent, contentArray.contains(where: isTimestampContent) {
            return true
        }
        guard let entityId else {
            return false
        }
        let domain = EntityDomain.domain(ofEntityId: entityId)
        let knownDomain = EntityDomain(rawValue: domain)
        if !hasContent || contentArray.contains(StateContentKey.state.rawValue) {
            if let knownDomain, EntityDomain.timestampState.contains(knownDomain) {
                return true
            }
            if let attributes, knownDomain == .sensor,
               SensorTimestampDeviceClass.contains(
                   deviceClass: attributes[EntityAttributeName.deviceClass.rawValue] as? String
               ) {
                return true
            }
        }
        return hasContent && contentArray.contains { timestampDomainContent(domain: domain, content: $0) != nil }
    }

    /// The pieces of what is shown for an entity, in order.
    ///
    /// - Parameters:
    ///   - stateObj: The entity.
    ///   - content: What to show: `state`, the other names of ``StateContentKey``, and attribute
    ///     names. `nil` shows the default for the entity's domain.
    ///   - name: The name shown for the `name` content.
    ///   - timeFormat: How moments in time are written, instead of the format each has by default.
    ///   - dashUnavailable: Whether an unavailable or unknown state reads as a dash.
    ///   - formatter: The formatter, for the state, the attributes and the names in words.
    public static func pieces(
        _ stateObj: DisplayEntity,
        content: [String]? = nil,
        name: String? = nil,
        timeFormat: TimestampRenderingFormat? = nil,
        dashUnavailable: Bool = false,
        formatter: EntityDisplayFormatter
    ) -> [StateContentPiece] {
        let contents = content.map(normalizeContent) ?? defaultContent(domain: stateObj.domain)

        let values = contents.compactMap { item -> StateContentPiece? in
            let piece = computeContent(
                item,
                stateObj,
                name: name,
                timeFormat: timeFormat,
                dashUnavailable: dashUnavailable,
                formatter: formatter
            )
            // The frontend drops what is empty, which an attribute's text can be.
            if case .text("") = piece {
                return nil
            }
            return piece
        }

        if values.isEmpty {
            return [.text(formatter.stateDisplay(stateObj))]
        }

        return values
    }

    // MARK: - One content

    /// The piece of one content, or `nil` when the entity has nothing to show for it. The steps
    /// are those of the frontend's `_computeContent`, in its order.
    private static func computeContent(
        _ content: String,
        _ stateObj: DisplayEntity,
        name: String?,
        timeFormat: TimestampRenderingFormat?,
        dashUnavailable: Bool,
        formatter: EntityDisplayFormatter
    ) -> StateContentPiece? {
        let key = StateContentKey(rawValue: content)

        if key == .state {
            return statePiece(stateObj, timeFormat: timeFormat, dashUnavailable: dashUnavailable, formatter: formatter)
        }
        if let named = namePiece(key, stateObj, name: name, formatter: formatter) {
            return named
        }
        if let timestamp = timestampPiece(content, stateObj, timeFormat: timeFormat, host: formatter.host) {
            return timestamp
        }
        if let special = specialPiece(key, stateObj, formatter: formatter) {
            return special
        }
        return attributePiece(content, stateObj, formatter: formatter)
    }

    private static func statePiece(
        _ stateObj: DisplayEntity,
        timeFormat: TimestampRenderingFormat?,
        dashUnavailable: Bool,
        formatter: EntityDisplayFormatter
    ) -> StateContentPiece {
        let noValue = stateObj.state == KnownEntityState.unavailable.rawValue ||
            stateObj.state == KnownEntityState.unknown.rawValue
        if dashUnavailable, noValue {
            return .text(unavailableDash)
        }
        let deviceClass = stateObj.attributes[EntityAttributeName.deviceClass.rawValue] as? String
        let isTimestampDomain = EntityDomain(rawValue: stateObj.domain).map(EntityDomain.timestampState.contains)
            ?? false
        if SensorTimestampDeviceClass.contains(deviceClass: deviceClass) || isTimestampDomain, !noValue {
            // The moment something started reads as how long it has been running; any other as
            // how long ago it was.
            let isUptime = deviceClass == SensorTimestampDeviceClass.uptime.rawValue
            return .timestamp(StateContentTimestamp(
                date: JSDate.parse(stateObj.state, localTimeZone: formatter.host.timeZone),
                format: timeFormat ?? TimestampRenderingFormat(type: isUptime ? .total : .relative),
                capitalize: true
            ))
        }

        return .text(formatter.stateDisplay(stateObj))
    }

    /// The piece of a content that is a name. The outer `nil` is a content that is not a name (or
    /// the `name` content when the caller gave none, which the frontend then takes for an
    /// attribute); the inner one a name there is nothing to show for.
    private static func namePiece(
        _ key: StateContentKey?,
        _ stateObj: DisplayEntity,
        name: String?,
        formatter: EntityDisplayFormatter
    ) -> StateContentPiece?? {
        if key == .name, let name, !name.isEmpty {
            return .text(name)
        }
        if key == .entityId {
            return .text(stateObj.entityId)
        }
        if let nameType = key?.nameType {
            let entityName = formatter.entityName(stateObj, nameType) ?? ""
            return .some(entityName.isEmpty ? nil : .text(entityName))
        }
        return nil
    }

    /// The piece of a content that is a moment in time, or `nil` when it is not one or the entity
    /// has nothing for it.
    private static func timestampPiece(
        _ content: String,
        _ stateObj: DisplayEntity,
        timeFormat: TimestampRenderingFormat?,
        host: HostEnvironment
    ) -> StateContentPiece? {
        let domainFormat = timestampDomainContent(domain: stateObj.domain, content: content)
        guard let date = timestampDate(content, stateObj, hasDomainContent: domainFormat != nil, host: host) else {
            return nil
        }
        return .timestamp(StateContentTimestamp(
            date: date.value,
            format: timeFormat ?? domainFormat?.map { TimestampRenderingFormat(type: $0) } ?? .relative,
            capitalize: true
        ))
    }

    /// The piece of a content that only means something for the entity's domain, or `nil` for any
    /// other content.
    private static func specialPiece(
        _ key: StateContentKey?,
        _ stateObj: DisplayEntity,
        formatter: EntityDisplayFormatter
    ) -> StateContentPiece? {
        guard let key, let domain = EntityDomain(rawValue: stateObj.domain),
              specialContentDomains[domain]?.contains(key) ?? false else {
            return nil
        }
        switch key {
        case .installStatus:
            return .text(UpdateDisplay.computeUpdateStateDisplay(
                stateObj,
                formatter.localization,
                formatter.locale,
                { formatter.stateDisplay($0) },
                host: formatter.host
            ))
        case .remainingTime:
            return .timerRemaining(TimerDisplay.timer(
                stateObj,
                stateDisplay: formatter.stateDisplay(stateObj),
                host: formatter.host
            ))
        default:
            return nil
        }
    }

    /// The piece of a content that is an attribute, or `nil` when the entity does not have it or
    /// it is one that is hidden at zero.
    private static func attributePiece(
        _ content: String,
        _ stateObj: DisplayEntity,
        formatter: EntityDisplayFormatter
    ) -> StateContentPiece? {
        let attribute = JSValue(stateObj.attributes[content])

        if attribute.isNullish {
            return nil
        }
        if let domain = EntityDomain(rawValue: stateObj.domain), let name = EntityAttributeName(rawValue: content),
           hiddenZeroAttributesDomains[domain]?.contains(name) ?? false, !attribute.isTruthy {
            return nil
        }

        return .text(formatter.attributeValueDisplay(stateObj, attribute: content))
    }

    // MARK: - Moments in time

    /// A date the entity may or may not have been able to give: `value` is `nil` for something
    /// that is there but is not a date.
    private struct PossibleDate {
        var value: Date?
    }

    private static func isTimestampContent(_ content: String) -> Bool {
        switch StateContentKey(rawValue: content) {
        case .lastUpdated, .lastChanged, .lastTriggered: return true
        default: return false
        }
    }

    /// The format of an attribute that is listed as a moment in time for its domain. The outer
    /// `nil` is an attribute that is not listed, the inner one a listed attribute with no format
    /// of its own.
    private static func timestampDomainContent(domain: String, content: String) -> TimestampRenderingType?? {
        guard let domain = EntityDomain(rawValue: domain), let attribute = EntityAttributeName(rawValue: content),
              let contents = timestampDomainContents[domain], let format = contents[attribute] else {
            return nil
        }
        return .some(format)
    }

    /// The moment a content stands for, or `nil` when the content is not one that is shown as a
    /// moment or the entity has nothing for it.
    private static func timestampDate(
        _ content: String,
        _ stateObj: DisplayEntity,
        hasDomainContent: Bool,
        host: HostEnvironment
    ) -> PossibleDate? {
        let key = StateContentKey(rawValue: content)
        if key == .lastUpdated {
            return stateObj.lastUpdated.map { PossibleDate(value: $0) }
        }
        if key == .lastChanged {
            return stateObj.lastChanged.map { PossibleDate(value: $0) }
        }
        if stateObj.domain == EntityDomain.inputDatetime.rawValue, key == .timestamp {
            // Seconds since 1970. An entity without it has nothing to show.
            let seconds = JSValue(stateObj.attributes[EntityAttributeName.timestamp.rawValue]).number
            return seconds.isNaN ? nil : PossibleDate(value: date(milliseconds: seconds * 1000))
        }
        guard key == .lastTriggered || hasDomainContent else {
            return nil
        }
        // `new Date(value)`: a string is read as a date, a number as milliseconds since 1970.
        let value = JSValue(stateObj.attributes[content])
        switch value {
        case let .string(string):
            return string.isEmpty ? nil : PossibleDate(value: JSDate.parse(string, localTimeZone: host.timeZone))
        case let .number(number):
            return number.isNaN ? nil : PossibleDate(value: date(milliseconds: number))
        case .bool, .array, .object:
            return value.isTruthy ? PossibleDate(value: nil) : nil
        case .undefined, .null:
            return nil
        }
    }

    /// A JavaScript time value as a date, or `nil` beyond what a JavaScript date can hold.
    private static func date(milliseconds: Double) -> Date? {
        guard milliseconds.isFinite, abs(milliseconds) <= 8.64e15 else {
            return nil
        }
        return Date(timeIntervalSince1970: milliseconds / 1000)
    }
}
