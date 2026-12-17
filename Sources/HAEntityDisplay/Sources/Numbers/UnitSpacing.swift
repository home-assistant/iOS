import Foundation

/// What goes between a number and its unit, a port of the frontend's
/// `src/common/translations/blank_before_percent.ts` and `blank_before_unit.ts`.
public enum UnitSpacing {
    /// A no-break space, so a value and its unit stay on one line.
    static let noBreakSpace = "\u{00A0}"

    /// The space before a percent sign, which only some languages have.
    public static func blankBeforePercent(_ localeOptions: FrontendLocale) -> String {
        BlankBeforePercentLanguage(rawValue: localeOptions.language) == nil ? "" : noBreakSpace
    }

    /// The space before a unit: none before a degree sign, the language's own before a percent
    /// sign, and a no-break space before anything else.
    public static func blankBeforeUnit(_ unit: String, _ localeOptions: FrontendLocale?) -> String {
        if unit == DisplayUnit.degree.rawValue {
            return ""
        }
        if let localeOptions, unit == DisplayUnit.percent.rawValue {
            return blankBeforePercent(localeOptions)
        }
        return noBreakSpace
    }
}
