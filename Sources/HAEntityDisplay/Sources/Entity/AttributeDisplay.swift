import Foundation

/// A port of the frontend's `src/common/entity/compute_attribute_display.ts`: an attribute's value
/// and its name as the user reads them.
public enum AttributeDisplay {
    /// The value of an attribute in words.
    ///
    /// - Parameters:
    ///   - localize: The translations.
    ///   - stateObj: The entity.
    ///   - locale: The user's language and formatting.
    ///   - config: The server's configuration, for the units attributes do not carry themselves.
    ///   - entities: The registry entry of an entity id, for where its translations are.
    ///   - attribute: The name of the attribute.
    ///   - value: A value to display instead of the entity's own, formatted as if it were. Pass
    ///     `NSNull()` for JavaScript's `null`.
    ///   - host: The device.
    public static func computeAttributeValueDisplay(
        _ localize: FrontendLocalization,
        _ stateObj: DisplayEntity,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        _ entities: (String) -> EntityRegistryDisplayEntry?,
        _ attribute: String,
        _ value: Any? = nil,
        host: HostEnvironment = .current
    ) -> String {
        computeAttributeValueToParts(localize, stateObj, locale, config, entities, attribute, value, host: host)
            .map(\.value)
            .joined()
    }

    /// The value of an attribute in parts: the value, its unit, and what goes between them. The
    /// parameters are those of ``computeAttributeValueDisplay(_:_:_:_:_:_:_:host:)``.
    public static func computeAttributeValueToParts(
        _ localize: FrontendLocalization,
        _ stateObj: DisplayEntity,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        _ entities: (String) -> EntityRegistryDisplayEntry?,
        _ attribute: String,
        _ value: Any? = nil,
        host: HostEnvironment = .current
    ) -> [ValuePart] {
        let attributeValue = JSValue(value ?? stateObj.attributes[attribute])
        let domain = stateObj.domain

        switch attributeValue {
        // Null value, the state is unknown
        case .null, .undefined:
            return [ValuePart(type: .value, value: localize.string(.stateDefaultUnknown))]

        // Number value, return formatted number
        case let .number(number):
            return numberParts(number, stateObj, locale, config, attribute)

        case let .string(string):
            // Device class attribute, return the integration's translated name
            if attribute == EntityAttributeName.deviceClass.rawValue,
               let deviceClassName = localize.localize(
                   BackendTranslationKey.componentName(domain: domain, deviceClass: string)
               ) {
                return [ValuePart(type: .value, value: deviceClassName)]
            }
            // Special handling in case this is a string with a known format
            if let date = dateValue(string, locale, config, host: host) {
                return [ValuePart(type: .value, value: date)]
            }

        // Values are objects, render object
        case .object:
            return [ValuePart(type: .value, value: attributeValue.json)]

        case let .array(array):
            if array.contains(where: { JSValue($0).isObject }) {
                return [ValuePart(type: .value, value: attributeValue.json)]
            }
            // If this is an array, try to determine the display value for each item
            let formattedValue = array.map { item in
                computeAttributeValueDisplay(
                    localize,
                    stateObj,
                    locale,
                    config,
                    entities,
                    attribute,
                    item,
                    host: host
                )
            }.joined(separator: ", ")
            return [ValuePart(type: .value, value: formattedValue)]

        case .bool:
            break
        }

        // We've explored all known value handling, so now we'll try to find a
        // translation for the value.
        let text = attributeValue.string
        let deviceClass = StateDisplay.truthyString(stateObj.attributes[EntityAttributeName.deviceClass.rawValue])
        let registryEntry = entities(stateObj.entityId)
        let translationKey = registryEntry?.translationKey.flatMap { $0.isEmpty ? nil : $0 }

        let formattedValue =
            translationKey.flatMap {
                localize.localize(BackendTranslationKey.entityAttributeState(
                    platform: registryEntry?.platform,
                    domain: domain,
                    translationKey: $0,
                    attribute: attribute,
                    value: text
                ))
            }
            ?? computeMemberAttributeValueDisplay(localize, stateObj, entities, attribute, text)
            ?? deviceClass.flatMap {
                localize.localize(BackendTranslationKey.componentAttributeState(
                    domain: domain,
                    deviceClass: $0,
                    attribute: attribute,
                    value: text
                ))
            }
            ?? localize.localize(BackendTranslationKey.componentAttributeState(
                domain: domain,
                attribute: attribute,
                value: text
            ))
            ?? text
        return [ValuePart(type: .value, value: formattedValue)]
    }

    /// The name of an attribute as the user reads it: its translation, or else the attribute name
    /// made presentable (`media_content_id` becomes "Media content ID").
    public static func computeAttributeNameDisplay(
        _ localize: FrontendLocalization,
        _ stateObj: DisplayEntity,
        _ entities: (String) -> EntityRegistryDisplayEntry?,
        _ attribute: String
    ) -> String {
        let deviceClass = StateDisplay.truthyString(stateObj.attributes[EntityAttributeName.deviceClass.rawValue])
        let domain = stateObj.domain
        let entity = entities(stateObj.entityId)
        let translationKey = entity?.translationKey.flatMap { $0.isEmpty ? nil : $0 }

        return translationKey.flatMap {
            localize.localize(BackendTranslationKey.entityAttributeName(
                platform: entity?.platform,
                domain: domain,
                translationKey: $0,
                attribute: attribute
            ))
        }
            ?? deviceClass.flatMap {
                localize.localize(BackendTranslationKey.componentAttributeName(
                    domain: domain,
                    deviceClass: $0,
                    attribute: attribute
                ))
            }
            ?? localize.localize(BackendTranslationKey.componentAttributeName(domain: domain, attribute: attribute))
            // Attributes every entity can have, which no integration translates
            ?? FrontendStringKey.attributeName(attribute).map(localize.string)
            ?? presentableName(attribute)
    }

    // MARK: - Values

    private static func numberParts(
        _ number: Double,
        _ stateObj: DisplayEntity,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        _ attribute: String
    ) -> [ValuePart] {
        let domain = stateObj.domain

        let formattedValue = EntityAttributeTables.formattedValue(
            domain: domain,
            attribute: attribute,
            value: number,
            locale: locale
        )
            // Formatting a number with no options cannot fail.
            ?? (try? NumberFormatting.formatNumber(.number(number), locale))
            ?? JSNumber.string(from: number)

        var unit = EntityAttributeTables.unit(domain: domain, attribute: attribute)?.rawValue

        if domain == EntityDomain.weather.rawValue {
            unit = WeatherUnit.getWeatherUnit(config, stateObj.attributes, attribute)
        } else if let name = EntityAttributeName(rawValue: attribute),
                  EntityAttributeTables.temperatureAttributes.contains(name) {
            unit = config.unitSystem[.temperature]
        }

        var parts = [ValuePart(type: .value, value: formattedValue)]

        if let unit, !unit.isEmpty {
            let literal = UnitSpacing.blankBeforeUnit(unit, locale)
            if !literal.isEmpty {
                parts.append(ValuePart(type: .literal, value: literal))
            }
            parts.append(ValuePart(type: .unit, value: unit))
        }
        return parts
    }

    /// A string that is a date or a timestamp, formatted as one. `nil` for any other string.
    private static func dateValue(
        _ attributeValue: String,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment
    ) -> String? {
        // Date handling
        guard DateStringPattern.isDate(attributeValue, allowCharsAfterDate: true) else {
            return nil
        }
        // Timestamp handling
        if DateStringPattern.isTimestamp(attributeValue),
           let date = JSDate.parse(attributeValue, localTimeZone: host.timeZone) {
            return DateTimeFormatting.formatDateTimeWithSeconds(date, locale, config, host: host)
        }

        // Date only, which is timezone agnostic, so parse and format it as
        // local time to keep the same calendar day
        if DateStringPattern.isDate(attributeValue),
           let date = JSDate.parse("\(attributeValue)T00:00", localTimeZone: host.timeZone) {
            var localLocale = locale
            localLocale.timeZone = .local
            return DateFormatting.formatDate(date, localLocale, config, host: host)
        }

        // Value was not a timestamp, so only do date formatting
        if let date = JSDate.parse(attributeValue, localTimeZone: host.timeZone) {
            return DateFormatting.formatDate(date, locale, config, host: host)
        }
        return nil
    }

    /// A group has no translations for the values of its members, for example the effects of a
    /// light group, so use the translation of a member.
    private static func computeMemberAttributeValueDisplay(
        _ localize: FrontendLocalization,
        _ stateObj: DisplayEntity,
        _ entities: (String) -> EntityRegistryDisplayEntry?,
        _ attribute: String,
        _ attributeValue: String
    ) -> String? {
        let domain = stateObj.domain
        for member in GroupMembers.computeGroupMemberEntries(stateObj, entities) {
            guard let translationKey = member.translationKey else { continue }
            if let translation = localize.localize(BackendTranslationKey.entityAttributeState(
                platform: member.platform,
                domain: domain,
                translationKey: translationKey,
                attribute: attribute,
                value: attributeValue
            )) {
                return translation
            }
        }
        return nil
    }

    // MARK: - Names

    /// The abbreviations the frontend writes in capitals when it makes a name out of an attribute.
    private enum Abbreviation: String, CaseIterable {
        case id
        case ip
        case mac
        case gps
    }

    /// An attribute name with spaces for underscores, its abbreviations in capitals and a capital
    /// first letter.
    private static func presentableName(_ attribute: String) -> String {
        var name = attribute.replacingOccurrences(of: "_", with: " ")
        for abbreviation in Abbreviation.allCases {
            // JavaScript's \b only knows ASCII word characters.
            name = name.replacingOccurrences(
                of: "(?<![A-Za-z0-9_])\(abbreviation.rawValue)(?![A-Za-z0-9_])",
                with: abbreviation.rawValue.uppercased(),
                options: .regularExpression
            )
        }
        return name.capitalizingFirstLetter()
    }
}
