import Foundation

/// A port of the frontend's `src/common/number/format_number.ts`: numbers written with the
/// separators the user chose.
public enum NumberFormatting {
    /// Whether an entity is considered numeric from the attributes it has: a unit of measurement
    /// or a state class.
    public static func isNumericFromAttributes(_ attributes: [String: Any]) -> Bool {
        JSValue(attributes[EntityAttributeName.unitOfMeasurement.rawValue]).isTruthy ||
            JSValue(attributes[EntityAttributeName.stateClass.rawValue]).isTruthy
    }

    /// The locales whose number conventions a preference stands for, in order of preference, or
    /// `nil` when the number follows the device.
    public static func numberFormatToLocale(_ localeOptions: FrontendLocale) -> [String]? {
        switch localeOptions.numberFormat {
        case .commaDecimal:
            // United States with fallback to English formatting: 1,234,567.89
            return ["en-US", "en"]
        case .decimalComma:
            // German with fallback to Spanish then Italian formatting: 1.234.567,89
            return ["de", "es", "it"]
        case .spaceComma:
            // French with fallback to Swedish and Czech formatting: 1 234 567,89
            return ["fr", "sv", "cs"]
        case .quoteDecimal:
            // German (Switzerland) formatting: 1'234'567.89
            return ["de-CH"]
        case .system:
            return nil
        case .language, .none, .unknown:
            return [localeOptions.language]
        }
    }

    /// Formats a number based on the user's preference, with thousands separators and a decimal
    /// character for legibility.
    ///
    /// - Parameters:
    ///   - num: The number to format. A string that is not a number comes back as it is.
    ///   - localeOptions: The user's language and formatting. Without it the number follows the
    ///     device.
    ///   - options: The options to format with. See ``getDefaultFormatOptions(_:_:)`` for what
    ///     applies when they name no fraction digits.
    ///   - host: The device, for the `system` number format.
    /// - Throws: ``NumberFormatError`` for options `Intl.NumberFormat` refuses.
    public static func formatNumber(
        _ num: NumberInput,
        _ localeOptions: FrontendLocale? = nil,
        _ options: NumberFormatOptions? = nil,
        host: HostEnvironment = .current
    ) throws -> String {
        guard let format = try numberFormat(num, localeOptions, options, host: host) else {
            return num.text
        }
        return format.format(num.number)
    }

    /// Formats a number like ``formatNumber(_:_:_:host:)`` and appends the unit, separated by the
    /// spacing the unit and the language expect. Nothing is appended for an empty unit.
    public static func formatNumberWithUnit(
        _ num: NumberInput,
        _ unit: String?,
        _ localeOptions: FrontendLocale? = nil,
        _ options: NumberFormatOptions? = nil,
        host: HostEnvironment = .current
    ) throws -> String {
        let formatted = try formatNumber(num, localeOptions, options, host: host)
        guard let unit, !unit.isEmpty else {
            return formatted
        }
        return formatted + UnitSpacing.blankBeforeUnit(unit, localeOptions) + unit
    }

    /// The formatted number in parts, like `Intl.NumberFormat.prototype.formatToParts()`. The
    /// parameters are those of ``formatNumber(_:_:_:host:)``.
    public static func formatNumberToParts(
        _ num: NumberInput,
        _ localeOptions: FrontendLocale? = nil,
        _ options: NumberFormatOptions? = nil,
        host: HostEnvironment = .current
    ) throws -> [NumberPart] {
        guard let format = try numberFormat(num, localeOptions, options, host: host) else {
            return [NumberPart(type: .literal, value: num.text)]
        }
        return format.formatToParts(num.number)
    }

    /// The options that make an entity's state an integer or give it the precision its registry
    /// entry asks for, or `nil` when the state is formatted as it is.
    ///
    /// - Parameters:
    ///   - state: The state of the entity.
    ///   - attributes: The attributes of the entity, read for `step`.
    ///   - entity: The registry entry of the entity, read for its display precision.
    public static func getNumberFormatOptions(
        state: String?,
        attributes: [String: Any]?,
        entity: EntityRegistryDisplayEntry? = nil
    ) -> NumberFormatOptions? {
        if let precision = entity?.displayPrecision {
            return NumberFormatOptions(minimumFractionDigits: precision, maximumFractionDigits: precision)
        }
        let step = JSValue(attributes?[EntityAttributeName.step.rawValue]).number
        let value = state.map(JSNumber.number(from:)) ?? .nan
        if JSNumber.isInteger(step), JSNumber.isInteger(value) {
            return NumberFormatOptions(maximumFractionDigits: 0)
        }
        return nil
    }

    /// The options a number is formatted with when the caller's leave the fraction digits open.
    ///
    /// A number gets at most two decimals. A numeric string keeps exactly the decimals it has, so
    /// the trailing zeros a sensor reports stay (`"1013.00"` is `1,013.00`).
    public static func getDefaultFormatOptions(
        _ num: NumberInput,
        _ options: NumberFormatOptions? = nil
    ) -> NumberFormatOptions {
        var defaultOptions = options ?? NumberFormatOptions()
        if defaultOptions.maximumFractionDigits == nil {
            defaultOptions.maximumFractionDigits = 2
        }

        guard case let .string(string) = num else {
            return defaultOptions
        }

        // Keep decimal trailing zeros if they are present in a string numeric value
        if options == nil || (options?.minimumFractionDigits == nil && options?.maximumFractionDigits == nil) {
            let pieces = string.split(separator: ".", omittingEmptySubsequences: false)
            let digits = min(pieces.count > 1 ? pieces[1].utf16.count : 0, IntlNumberFormat.maximumFractionDigitsLimit)
            defaultOptions.minimumFractionDigits = digits
            defaultOptions.maximumFractionDigits = digits
        }

        return defaultOptions
    }

    /// The Foundation locale for a list of locales as `Intl` takes it: the first one, or the
    /// device's when there is none.
    static func intlLocale(_ identifiers: [String]?, host: HostEnvironment) -> Locale {
        guard let identifier = identifiers?.first else {
            return host.locale
        }
        return Locale(identifier: identifier)
    }

    /// The formatter the frontend would build for a number, or `nil` when it would display the
    /// input as it is: a string that is not a number, or an empty string without grouping.
    private static func numberFormat(
        _ num: NumberInput,
        _ localeOptions: FrontendLocale?,
        _ options: NumberFormatOptions?,
        host: HostEnvironment
    ) throws -> IntlNumberFormat? {
        let locale = localeOptions.flatMap(numberFormatToLocale)
        let isNumber = !num.number.isNaN

        if localeOptions?.numberFormat != FrontendNumberFormat.none, isNumber {
            return try IntlNumberFormat(
                locale: intlLocale(locale, host: host),
                options: getDefaultFormatOptions(num, options)
            )
        }

        if isNumber, num != .string(""), localeOptions?.numberFormat == FrontendNumberFormat.none {
            // If NumberFormat is none, use en-US format without grouping.
            var ungrouped = options ?? NumberFormatOptions()
            ungrouped.useGrouping = false
            return try IntlNumberFormat(
                locale: Locale(identifier: "en-US"),
                options: getDefaultFormatOptions(num, ungrouped)
            )
        }

        return nil
    }
}
