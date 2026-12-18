import Foundation
import HAEntityDisplay
import HAKit

/// Turns an entity into what a card shows of it: an icon, a color, a name and a line about its
/// state.
///
/// How an entity reads and what colour it takes are the frontend's rules, ported: its state and
/// attributes are written by `HAEntityDisplay` from the user's formats and the server's own
/// translations, so a tile says what the same tile says in the browser. Only an entity's icon
/// comes from the app, through the describer.
public struct DashboardEntityPresenter {
    public let hass: HomeAssistantSnapshot
    public let strings: DashboardStrings
    public let describer: DashboardEntityDescriber
    /// The icons each integration gives its own entities, by platform, domain and translation
    /// key: the `resources` of the server's `frontend/get_icons` for the `entity` category.
    public var platformIcons: HADashboardValue?
    /// The user's language and formats, the server's translations, units and time zone.
    public let wording: DashboardWording

    private let locale: FrontendLocale
    private let configuration: ServerConfiguration

    public init(
        hass: HomeAssistantSnapshot,
        strings: DashboardStrings,
        describer: DashboardEntityDescriber,
        platformIcons: HADashboardValue? = nil,
        wording: DashboardWording = DashboardWording()
    ) {
        self.hass = hass
        self.strings = strings
        self.describer = describer
        self.platformIcons = platformIcons
        self.wording = wording
        self.locale = FrontendLocale(
            userData: wording.userData?.objectValue?.compactMapValues(\.stringValue),
            fallbackLanguage: wording.fallbackLanguage
        )
        self.configuration = ServerConfiguration(
            timeZone: wording.timeZone ?? TimeZone.current.identifier,
            unitSystem: ServerUnitSystem(units: wording.unitSystem)
        )
    }

    /// The frontend's separator between the pieces of a line: "Heat · 21 °C".
    public static let separator = StateContent.separator

    /// The server's temperature unit, for the attributes that carry none of their own.
    public var temperatureUnit: String {
        configuration.unitSystem[.temperature] ?? Self.defaultTemperatureUnit
    }

    private static let defaultTemperatureUnit = "°C"

    /// Writes states and attributes the way the frontend does, for this server and this user.
    public var formatter: EntityDisplayFormatter {
        EntityDisplayFormatter(
            locale: locale,
            config: configuration,
            localization: FrontendLocalization(
                backend: { [translations = wording.translations] in translations[$0] },
                frontend: { [strings] in strings.frontendString($0.rawValue) }
            ),
            entities: { [entities = hass.entities] entityId in
                entities[entityId].map {
                    EntityRegistryDisplayEntry(
                        displayPrecision: $0.displayPrecision,
                        translationKey: $0.translationKey,
                        platform: $0.platform
                    )
                }
            },
            entityName: { entity, type in
                switch type {
                case .device: name(.device, entityId: entity.entityId, entity: nil)
                case .area: name(.area, entityId: entity.entityId, entity: nil)
                case .floor: name(.floor, entityId: entity.entityId, entity: nil)
                case .parentDevice: nil
                }
            }
        )
    }

    // MARK: - Icon and color

    /// - Parameter override: an icon the card's configuration asks for, which wins.
    public func icon(entityId: String, entity: HAEntity?, override: String? = nil) -> MaterialDesignIcons {
        if let override, !override.isEmpty {
            return MaterialDesignIcons(serversideValueNamed: override, fallback: .helpCircleOutlineIcon)
        }
        if let entity {
            // As in the frontend: an icon set on the entity itself, then the one its integration
            // gives it, then the one its domain has for the state it is in.
            if entity.attributes.icon == nil, let icon = platformIcon(entityId: entityId, state: entity.state) {
                return MaterialDesignIcons(serversideValueNamed: icon, fallback: describer.icon(entity))
            }
            return describer.icon(entity)
        }
        if let icon = hass.entities[entityId]?.icon, !icon.isEmpty {
            return MaterialDesignIcons(serversideValueNamed: icon, fallback: .helpCircleOutlineIcon)
        }
        return Domain(entityId: entityId).map(describer.domainIcon) ?? .helpCircleOutlineIcon
    }

    private func platformIcon(entityId: String, state: String) -> String? {
        guard let entry = hass.entities[entityId], let platform = entry.platform, let key = entry.translationKey else {
            return nil
        }
        let icons = platformIcons?[platform]?[DashboardEntityState.domain(of: entityId)]?[key]
        return icons?["state"]?[state]?.stringValue ?? icons?["default"]?.stringValue
    }

    /// The icon an entity's integration gives one of the values an attribute can take (a fan's
    /// preset, a thermostat's fan mode), or `nil` when it gives none: `ha-attribute-icon`, as far
    /// as the integration's icons go.
    public func attributeIcon(_ attribute: String, value: String, of entity: HAEntity) -> MaterialDesignIcons? {
        guard let entry = hass.entities[entity.entityId], let platform = entry.platform,
              let key = entry.translationKey,
              let icons = platformIcons?[platform]?[entity.domain]?[key]?["state_attributes"]?[attribute],
              let name = icons["state"]?[value]?.stringValue ?? icons["default"]?.stringValue else {
            return nil
        }
        return MaterialDesignIcons(serversideValueNamed: name, fallback: .helpCircleOutlineIcon)
    }

    /// Whether the entity counts as active in the state it is in, as the frontend decides it.
    public func isActive(_ entity: HAEntity?) -> Bool {
        guard let entity else {
            return false
        }
        return EntityStateActivity.isActive(entityId: entity.entityId, state: entity.state)
    }

    /// The colour of an entity in the state it is in: the frontend's `--tile-color`, as
    /// `hui-tile-card` works it out, in the terms a theme turns into a colour.
    ///
    /// - Parameter override: a colour the card's configuration names. It only shows while the
    ///   entity is active.
    public func themedColor(entity: HAEntity?, override: String? = nil) -> DashboardEntityColor {
        guard let entity else {
            return DashboardEntityColor(isActive: false, fallback: .inactive)
        }
        let isActive = isActive(entity)
        var color = DashboardEntityColor(
            configuredName: override,
            isActive: isActive,
            // What a tile is when nothing gives it a colour: the icons' blue when active, grey at rest.
            fallback: isActive ? .icon : .inactive
        )
        // The domain it is shown as, which for a group of lights standing in for a light is a light.
        let domain = Domain(rawValue: entity.domain)
        // A person's colour is on the badge that says where they are.
        if domain == .person || domain == .deviceTracker {
            return color
        }
        if domain == .light {
            color.lightRGB = (entity.attributes.dictionary["rgb_color"] as? [NSNumber])?.map(\.doubleValue)
        }
        color.themeVariables = EntityStateColor.properties(
            entityId: entity.entityId,
            state: entity.state,
            attributes: entity.attributes.dictionary
        ) ?? []
        return color
    }

    /// The colour of an entity's icon on the row that names it, in its details and among a
    /// group's members: the frontend's `state-badge` told to colour by state.
    ///
    /// Unlike a tile, an entity at rest keeps the colour every icon has
    /// (`--state-inactive-color: initial`) unless its kind has a colour for being at rest.
    public func themedBadgeColor(entity: HAEntity) -> DashboardEntityColor {
        var color = themedColor(entity: entity)
        color.themeVariables.removeAll { $0 == StateColorVariable.inactive.rawValue }
        color.fallback = .icon
        return color
    }

    // MARK: - Text

    /// The entity's full name, its device's in front of its own: what the frontend shows when a
    /// card does not say otherwise.
    ///
    /// It is put together from the registries, as the frontend does. The state's `friendly_name`
    /// is only the fallback for an entity the registry does not know.
    public func name(entityId: String, entity: HAEntity?) -> String {
        let context = hass.context(of: entityId)
        if let entry = context.entry {
            if entry.hasEntityName {
                let parts = [context.device?.displayName, entry.name].compactMap { $0 }.filter { !$0.isEmpty }
                if !parts.isEmpty {
                    return parts.joined(separator: " ")
                }
            } else if let name = entry.name, !name.isEmpty {
                return name
            }
        }
        if let name = entity?.attributes.dictionary["friendly_name"] as? String, !name.isEmpty {
            return name
        }
        return entityId
    }

    /// A line of text as a card configures it, or as `defaultParts` say when it does not.
    ///
    /// A line that says something about the entity's state is written by the frontend's rules for
    /// `state_content`: an attribute the entity does not have is left out, and when nothing is
    /// left the state is said. A line of names and fixed text is put together as it is.
    ///
    /// - Returns: `nil` when the line is hidden or has nothing to say.
    public func text(
        _ content: HADashboardEntityContent?,
        defaultParts: [HADashboardEntityContentPart],
        entityId: String,
        entity: HAEntity?
    ) -> String? {
        let parts: [HADashboardEntityContentPart]
        switch content {
        case .hidden:
            return nil
        case let .text(text):
            return text
        case let .parts(configured):
            parts = configured
        case nil:
            parts = defaultParts
        }

        let values: [String?]
        if parts.contains(where: \.isAboutState) {
            guard let entity else {
                return strings.entityNotFound
            }
            values = stateContent(parts, entityId: entityId, entity: entity)
        } else {
            values = parts.map { value(of: $0, entityId: entityId, entity: entity) }
        }
        // A device and the entity that is its main feature have one name between them, which is
        // said once.
        let pieces = values.compactMap { $0 }.filter { !$0.isEmpty }.reduce(into: [String]()) { pieces, piece in
            if pieces.last != piece {
                pieces.append(piece)
            }
        }
        let line = pieces.joined(separator: Self.separator)
        return line.isEmpty ? nil : line
    }

    /// What a tile says under an entity's name when its configuration leaves it alone: the
    /// frontend's `DEFAULT_STATE_CONTENT_DOMAINS`.
    public static func defaultStateParts(forDomain domain: String) -> [HADashboardEntityContentPart] {
        StateContent.defaultContent(domain: domain).map(HADashboardEntityContentPart.init(stateContentWord:))
    }

    /// The entity's state in words, as the frontend writes it: translated by its integration,
    /// or a number in the user's format with its unit.
    public func stateText(_ entity: HAEntity) -> String {
        formatter.stateDisplay(Self.display(entity))
    }

    /// What one state of an entity is called, which can depend on its device class.
    public func stateName(_ state: String, of entity: HAEntity) -> String {
        formatter.stateDisplay(Self.display(entity), state: state)
    }

    /// What one state of a domain is called, for when there is no entity to ask.
    public func stateName(_ state: String, domain: String) -> String {
        formatter.stateDisplay(DisplayEntity(entityId: "\(domain).\(domain)", state: state, attributes: [:]))
    }

    /// What a kind of entity of a domain is called ("Door", "Garage door"), in the server's
    /// words. Without a translation, the device class as a sentence: "Glass break".
    public func deviceClassName(_ deviceClass: String, domain: Domain) -> String {
        wording.translations["component.\(domain.rawValue).entity_component.\(deviceClass).name"]
            ?? deviceClass.replacingOccurrences(of: "_", with: " ").leadingCapitalized
    }

    /// What a domain is called, in the server's words when it sent its integrations' titles.
    public func domainName(_ domain: Domain) -> String {
        wording.translations["component.\(domain.rawValue).title"] ?? domain.rawValue
    }

    /// A number with exactly `decimals` decimals, in the user's format: how the frontend shows
    /// what a display precision does to a reading.
    public func number(_ number: Double, decimals: Int) -> String {
        let options = NumberFormatOptions(minimumFractionDigits: decimals, maximumFractionDigits: decimals)
        return (try? NumberFormatting.formatNumber(.number(number), locale, options)) ?? "\(number)"
    }

    /// What an integration is called: the title the server has for it, in the user's language.
    /// Where the server sent none, the name it knows the integration by is spelled out: "Demo",
    /// "Philips Hue".
    public func integrationName(_ platform: String) -> String {
        wording.translations["component.\(platform).title"] ?? Self.spelledOut(platform)
    }

    /// A name the server writes with underscores, as words: "philips_hue" is "Philips Hue".
    private static func spelledOut(_ identifier: String) -> String {
        identifier.split(separator: "_").map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined(separator: " ")
    }

    /// One of an entity's attributes in words, with the unit its meaning implies.
    ///
    /// - Parameter value: a value to write in place of the one the entity has now: one of the
    ///   options the attribute can take.
    public func attributeText(_ attribute: String, of entity: HAEntity, value: Any? = nil) -> String {
        formatter.attributeValueDisplay(Self.display(entity), attribute: attribute, value: value)
    }

    /// What one of an entity's attributes is called.
    public func attributeName(_ attribute: String, of entity: HAEntity) -> String {
        formatter.attributeNameDisplay(Self.display(entity), attribute: attribute)
    }

    // MARK: - Dates and times

    /// The user's language, for the words the system writes ("today", "5 minutes ago").
    public var language: Locale {
        Locale(identifier: locale.language)
    }

    /// The time zone dates are written in: the device's or the server's, as the user's profile asks.
    public var timeZone: TimeZone {
        TimeZone(identifier: TimeZoneResolution.resolveTimeZone(locale.timeZone, configuration.timeZone)) ?? .current
    }

    /// Whether the user's clock has an AM and a PM.
    public var usesAmPm: Bool {
        TimeFormatting.useAmPm(locale)
    }

    /// A time of day on the user's clock: "9:15 PM" or "21:15".
    public func timeText(_ date: Date) -> String {
        TimeFormatting.formatTime(date, locale, configuration)
    }

    /// A time of day to the second: "9:15:24 PM" or "21:15:24".
    public func timeWithSecondsText(_ date: Date) -> String {
        TimeFormatting.formatTimeWithSeconds(date, locale, configuration)
    }

    /// A date in figures, in the order the user's profile asks: "8/10/2021".
    public func numericDateText(_ date: Date) -> String {
        DateFormatting.formatDateNumeric(date, locale, configuration)
    }

    /// A day of the week, shortly: "Tue".
    public func weekdayText(_ date: Date) -> String {
        DateFormatting.formatDateWeekdayShort(date, locale, configuration)
    }

    /// A number in the user's format, with the decimals it has: the frontend's `formatNumber`.
    public func number(_ number: Double) -> String {
        (try? NumberFormatting.formatNumber(.number(number), locale)) ?? "\(number)"
    }

    /// A date and a time to the second: "August 10, 2021 at 9:15:24 PM".
    public func dateTimeWithSecondsText(_ date: Date) -> String {
        DateTimeFormatting.formatDateTimeWithSeconds(date, locale, configuration)
    }

    /// A short date and time, with the year only when it is not this one: "Dec 18, 1:00 PM", as
    /// the frontend's date range writes its ends.
    public func shortDateTimeText(_ date: Date) -> String {
        // `Intl` joins the day and the time with a comma where Foundation says "at".
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let formatter = DateFormatter()
        formatter.locale = language
        formatter.timeZone = timeZone
        let thisYear = calendar.component(.year, from: Date()) == calendar.component(.year, from: date)
        formatter.setLocalizedDateFormatFromTemplate(thisYear ? "MMMd" : "MMMdy")
        return "\(formatter.string(from: date)), \(timeText(date))"
    }

    /// A stretch of time as the frontend's date range writes it: "Dec 18, 1:00 PM – Dec 18, 4:00 PM".
    public func dateRangeText(_ interval: DateInterval) -> String {
        "\(shortDateTimeText(interval.start)) – \(shortDateTimeText(interval.end))"
    }

    /// A date in words: "August 10, 2021".
    public func dateText(_ date: Date) -> String {
        DateFormatting.formatDate(date, locale, configuration)
    }

    /// What a chart writes under a mark of its time axis, which depends on how much time the
    /// axis spans: the frontend's `formatTimeLabel`.
    public func axisText(_ date: Date, spanning span: TimeInterval) -> String {
        let days = span / 86400
        if days > 88 {
            return DateFormatting.formatDateMonth(date, locale, configuration)
        }
        if days > 7 {
            return DateFormatting.formatDateVeryShort(date, locale, configuration)
        }
        if days > 2 {
            return DateFormatting.formatDateWeekdayShort(date, locale, configuration)
        }
        if span > 0, span < 5 * 60 {
            return timeWithSecondsText(date)
        }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        // Only the date, where a day begins.
        if calendar.startOfDay(for: date) == date {
            return DateFormatting.formatDateVeryShort(date, locale, configuration)
        }
        return timeText(date)
    }

    /// Whether a mark of a chart's time axis is one the frontend writes in bold, which is how it
    /// tells where a day, a month or a year begins: the `{bold|…}` of its `formatTimeLabel`.
    public func isAxisTextEmphasized(_ date: Date, spanning span: TimeInterval) -> Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let days = span / 86400
        if days > 88 {
            return calendar.component(.month, from: date) == 1
        }
        if days > 7 {
            return calendar.component(.day, from: date) == 1
        }
        if days > 2 || (span > 0 && span < 5 * 60) {
            return false
        }
        return calendar.startOfDay(for: date) == date
    }

    /// A number in the user's format, with at most one decimal, as the dashboards round the
    /// readings they write themselves.
    public func format(_ number: Double) -> String {
        let options = NumberFormatOptions(maximumFractionDigits: 1)
        return (try? NumberFormatting.formatNumber(.number(number), locale, options)) ?? "\(number)"
    }

    public static func display(_ entity: HAEntity) -> DisplayEntity {
        DisplayEntity(
            entityId: entity.entityId,
            state: entity.state,
            attributes: entity.attributes.dictionary,
            lastChanged: entity.lastChanged,
            lastUpdated: entity.lastUpdated
        )
    }

    /// The pieces of a line about an entity's state, in order.
    private func stateContent(
        _ parts: [HADashboardEntityContentPart],
        entityId: String,
        entity: HAEntity
    ) -> [String?] {
        let formatter = formatter
        let display = Self.display(entity)
        let ownName = name(.entity, entityId: entityId, entity: entity)
        let keys = parts.map(\.stateContentKey)
        if let keys = keys as? [String] {
            // The whole line is the frontend's to write, with its rule for a line left empty.
            return formatter.stateContent(display, content: keys, name: ownName).map(formatter.text(for:))
        }
        // A line with fixed text in it: each piece is written on its own.
        return zip(parts, keys).flatMap { part, key -> [String?] in
            guard let key else {
                return [value(of: part, entityId: entityId, entity: entity)]
            }
            // An attribute the entity does not have says nothing here, not the state in its place.
            if case let .attribute(attribute) = part, StateContentKey(rawValue: attribute) == nil,
               display.attributes[attribute] == nil || display.attributes[attribute] is NSNull {
                return []
            }
            return formatter.stateContent(display, content: [key], name: ownName).map(formatter.text(for:))
        }
    }

    /// A piece that names the entity or is a fixed text.
    private func value(of part: HADashboardEntityContentPart, entityId: String, entity: HAEntity?) -> String? {
        switch part {
        case let .name(type):
            return name(type, entityId: entityId, entity: entity)
        case let .text(text):
            return text
        case .entityId:
            return entityId
        case .state, .attribute, .unknown:
            return nil
        }
    }

    private func name(_ type: HADashboardEntityNameType, entityId: String, entity: HAEntity?) -> String? {
        let context = hass.context(of: entityId)
        switch type {
        case .entity:
            guard let entry = context.entry else {
                return name(entityId: entityId, entity: entity)
            }
            if entry.hasEntityName {
                // An entity that is its device's main feature has no name of its own; the
                // device's is then the only one there is.
                return entry.name ?? context.device?.displayName ?? name(entityId: entityId, entity: entity)
            }
            // An older integration writes the device's name into the entity's. Under a heading
            // that already says it, it is dropped.
            let fullName = name(entityId: entityId, entity: entity)
            if let deviceName = context.device?.displayName, fullName.hasPrefix(deviceName + " ") {
                return String(fullName.dropFirst(deviceName.count + 1)).leadingCapitalized
            }
            return fullName
        case .device:
            return context.device?.displayName
        case .area:
            return context.area?.name
        case .floor:
            return context.floor?.name
        case .unknown:
            return nil
        }
    }
}
