import Foundation

/// A port of the frontend's `src/common/entity/compute_state_display.ts`: the state of an entity
/// as the user reads it.
public enum StateDisplay {
    /// The state of an entity in words.
    ///
    /// - Parameters:
    ///   - localize: The translations.
    ///   - stateObj: The entity.
    ///   - locale: The user's language and formatting.
    ///   - config: The server's configuration.
    ///   - entities: The registry entry of an entity id, for its display precision and where its
    ///     translations are.
    ///   - state: A state to display instead of the entity's own, formatted as if it were.
    ///   - host: The device.
    public static func computeStateDisplay(
        _ localize: FrontendLocalization,
        _ stateObj: DisplayEntity,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        _ entities: (String) -> EntityRegistryDisplayEntry?,
        _ state: String? = nil,
        host: HostEnvironment = .current
    ) -> String {
        computeStateDisplayFromEntityAttributes(
            localize,
            locale,
            config,
            entities(stateObj.entityId),
            stateObj.entityId,
            stateObj.attributes,
            state ?? stateObj.state,
            host: host
        )
    }

    /// The state of an entity in words, from the pieces of the entity rather than the entity.
    public static func computeStateDisplayFromEntityAttributes(
        _ localize: FrontendLocalization,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        _ entity: EntityRegistryDisplayEntry?,
        _ entityId: String,
        _ attributes: [String: Any],
        _ state: String,
        host: HostEnvironment = .current
    ) -> String {
        computeStateToPartsFromEntityAttributes(
            localize,
            locale,
            config,
            entity,
            entityId,
            attributes,
            state,
            host: host
        )
        .map(\.value)
        .joined()
    }

    /// The state of an entity in parts: the value, its unit, and what goes between them. The
    /// parameters are those of ``computeStateDisplay(_:_:_:_:_:_:host:)``.
    public static func computeStateToParts(
        _ localize: FrontendLocalization,
        _ stateObj: DisplayEntity,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        _ entities: (String) -> EntityRegistryDisplayEntry?,
        _ state: String? = nil,
        host: HostEnvironment = .current
    ) -> [ValuePart] {
        computeStateToPartsFromEntityAttributes(
            localize,
            locale,
            config,
            entities(stateObj.entityId),
            stateObj.entityId,
            stateObj.attributes,
            state ?? stateObj.state,
            host: host
        )
    }

    /// The state of an entity in parts, from the pieces of the entity rather than the entity.
    public static func computeStateToPartsFromEntityAttributes(
        _ localize: FrontendLocalization,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        _ entity: EntityRegistryDisplayEntry?,
        _ entityId: String,
        _ attributes: [String: Any],
        _ state: String,
        host: HostEnvironment = .current
    ) -> [ValuePart] {
        if let known = KnownEntityState(rawValue: state), let key = FrontendStringKey.stateDefault(known) {
            return [ValuePart(type: .value, value: localize.string(key))]
        }

        let domain = EntityDomain.domain(ofEntityId: entityId)
        let knownDomain = EntityDomain(rawValue: domain)
        let isNumberDomain = knownDomain.map(EntityDomain.numerical.contains) ?? false
        let isSensorDomain = knownDomain == .sensor
        let deviceClass = attributes[EntityAttributeName.deviceClass.rawValue] as? String
        let unitOfMeasurement = truthyString(attributes[EntityAttributeName.unitOfMeasurement.rawValue])

        // Numeric values (by attributes, number domain,
        // or numeric sensor device class) use formatNumber.
        if NumberFormatting.isNumericFromAttributes(attributes) ||
            isNumberDomain ||
            (isSensorDomain && SensorNumericDeviceClass.isNumeric(deviceClass: deviceClass)) {
            return numericParts(
                localize,
                locale,
                entity,
                domain: domain,
                attributes: attributes,
                deviceClass: deviceClass,
                unitOfMeasurement: unitOfMeasurement,
                state: state,
                host: host
            )
        }

        if let knownDomain, EntityDomain.dateTime.contains(knownDomain) {
            return [ValuePart(type: .value, value: dateTimeValue(state, locale, config, host: host))]
        }

        // state is a timestamp
        if knownDomain.map(EntityDomain.timestampState.contains) ?? false ||
            (isSensorDomain && SensorTimestampDeviceClass.contains(deviceClass: deviceClass)) {
            // A state that is not a date makes the browser's formatter throw, and the frontend
            // then shows the state as it is.
            guard let date = JSDate.parse(state, localTimeZone: host.timeZone) else {
                return [ValuePart(type: .value, value: state)]
            }
            let value = DateTimeFormatting.formatDateTime(date, locale, config, host: host)
            return [ValuePart(type: .value, value: value)]
        }

        let translationKey = entity?.translationKey.flatMap { $0.isEmpty ? nil : $0 }
        let value =
            translationKey.flatMap {
                localize.localize(BackendTranslationKey.entityState(
                    platform: entity?.platform,
                    domain: domain,
                    translationKey: $0,
                    state: state
                ))
            }
            // Return device class translation
            ?? truthyString(attributes[EntityAttributeName.deviceClass.rawValue]).flatMap {
                localize.localize(BackendTranslationKey.componentState(domain: domain, deviceClass: $0, state: state))
            }
            // Return default translation
            ?? localize.localize(BackendTranslationKey.componentState(domain: domain, state: state))
            // We don't know! Return the raw state.
            ?? state
        return [ValuePart(type: .value, value: value)]
    }

    // MARK: - Numbers

    private static func numericParts(
        _ localize: FrontendLocalization,
        _ locale: FrontendLocale,
        _ entity: EntityRegistryDisplayEntry?,
        domain: String,
        attributes: [String: Any],
        deviceClass: String?,
        unitOfMeasurement: String?,
        state: String,
        host: HostEnvironment
    ) -> [ValuePart] {
        // state is duration
        if deviceClass == SensorNumericDeviceClass.duration.rawValue,
           let durationUnit = unitOfMeasurement.flatMap(DurationUnit.init(rawValue:)),
           let value = try? DurationFormatting.formatDuration(locale, state, durationUnit, entity?.displayPrecision) {
            return [ValuePart(type: .value, value: value)]
        }
        // A duration that cannot be put in words falls through to the default formatting.

        let numberFormatOptions = NumberFormatting.getNumberFormatOptions(
            state: state,
            attributes: attributes,
            entity: entity
        )

        // state is monetary
        if deviceClass == SensorNumericDeviceClass.monetary.rawValue,
           let parts = monetaryParts(state, locale, unitOfMeasurement, numberFormatOptions, host: host),
           !parts.isEmpty {
            return parts
        }
        // A unit that is not a currency falls through to the default formatting too.

        // default processing of numeric values
        // Options the browser's formatter refuses (a display precision out of range) would break
        // the frontend's rendering. The state is shown as it is instead.
        let value = (try? NumberFormatting.formatNumber(.string(state), locale, numberFormatOptions, host: host))
            ?? state

        let translationKey = entity?.translationKey.flatMap { $0.isEmpty ? nil : $0 }
        let unit = translationKey.flatMap {
            localize.localize(BackendTranslationKey.entityUnitOfMeasurement(
                platform: entity?.platform,
                domain: domain,
                translationKey: $0
            ))
        } ?? unitOfMeasurement

        if let unit {
            return [
                ValuePart(type: .value, value: value),
                ValuePart(type: .literal, value: UnitSpacing.blankBeforeUnit(unit, locale)),
                ValuePart(type: .unit, value: unit),
            ]
        }

        return [ValuePart(type: .value, value: value)]
    }

    /// The parts of an amount of money, or `nil` when it cannot be formatted as one.
    private static func monetaryParts(
        _ state: String,
        _ locale: FrontendLocale,
        _ currency: String?,
        _ numberFormatOptions: NumberFormatOptions?,
        host: HostEnvironment
    ) -> [ValuePart]? {
        var options = NumberFormatOptions(style: .currency, currency: currency, minimumFractionDigits: 2)
        // Override monetary options with number format
        if let numberFormatOptions {
            options.minimumFractionDigits = numberFormatOptions.minimumFractionDigits ?? options.minimumFractionDigits
            options.maximumFractionDigits = numberFormatOptions.maximumFractionDigits ?? options.maximumFractionDigits
        }
        guard let parts = try? NumberFormatting.formatNumberToParts(.string(state), locale, options, host: host) else {
            return nil
        }

        var valueParts: [ValuePart] = []
        for part in parts {
            guard let type = monetaryType(part.type) else { continue }
            // Merge consecutive value parts so the number stays a single part
            // (e.g. "-" + "12" + "." + "00" → "-12.00")
            if type == .value, let last = valueParts.last, last.type == .value {
                valueParts[valueParts.count - 1].value += part.value
            } else {
                valueParts.append(ValuePart(type: type, value: part.value))
            }
        }
        return valueParts
    }

    /// Maps the parts of a formatted number to the parts of a monetary state, the frontend's
    /// `MONETARY_TYPE_MAP`. A part with no entry is left out.
    private static func monetaryType(_ type: NumberPartType) -> ValuePartType? {
        switch type {
        case .integer, .group, .decimal, .fraction, .minusSign, .plusSign: return .value
        case .literal: return .literal
        case .currency: return .unit
        case .percentSign, .infinity, .nan: return nil
        }
    }

    // MARK: - Dates and times

    /// The state of a date, time or input datetime entity: a date and/or a time with no time zone.
    private static func dateTimeValue(
        _ state: String,
        _ locale: FrontendLocale,
        _ config: ServerConfiguration,
        host: HostEnvironment
    ) -> String {
        // These are timezone agnostic, so we should NOT use the system timezone here: the state is
        // read and written in the same zone, which leaves the clock time as it is.
        var localLocale = locale
        localLocale.timeZone = .local

        let components = state.split(separator: " ", omittingEmptySubsequences: false)
        if components.count == 2 {
            // Date and time.
            guard let date = JSDate.parse(components.joined(separator: "T"), localTimeZone: host.timeZone) else {
                return state
            }
            return DateTimeFormatting.formatDateTime(date, localLocale, config, host: host)
        }
        if components.count == 1 {
            if state.contains("-") {
                // Date only.
                guard let date = JSDate.parse("\(state)T00:00", localTimeZone: host.timeZone) else {
                    return state
                }
                return DateFormatting.formatDate(date, localLocale, config, host: host)
            }
            if state.contains(":") {
                // Time only, on today's date as the frontend has it: the UTC one.
                var calendar = Calendar(identifier: .gregorian)
                calendar.timeZone = .gmt
                let today = calendar.dateComponents([.year, .month, .day], from: host.now())
                let day = String(
                    format: "%04d-%02d-%02d",
                    today.year ?? 1970,
                    today.month ?? 1,
                    today.day ?? 1
                )
                guard let date = JSDate.parse("\(day)T\(state)", localTimeZone: host.timeZone) else {
                    return state
                }
                return TimeFormatting.formatTime(date, localLocale, config, host: host)
            }
        }
        return state
    }

    /// A value as a string when JavaScript would take it for one that is there: a non-empty
    /// string, or a number that is not zero.
    static func truthyString(_ value: Any?) -> String? {
        let value = JSValue(value)
        guard value.isTruthy else {
            return nil
        }
        switch value {
        case .string, .number, .bool: return value.string
        case .undefined, .null, .array, .object: return nil
        }
    }
}
