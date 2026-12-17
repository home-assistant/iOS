import Foundation

/// The user's language and formatting preferences, the frontend's `FrontendLocaleData`
/// (`src/data/translation.ts`, `hass.locale`).
///
/// Everything this package writes goes through it: which separators a number gets, whether a time
/// has AM and PM, the order of a numeric date, and whose time zone a date is read in.
public struct FrontendLocale: Hashable, Sendable {
    /// The BCP 47 tag of the user's language, such as `en`, `en-GB` or `pt-BR`.
    public var language: String
    public var numberFormat: FrontendNumberFormat
    public var timeFormat: FrontendTimeFormat
    public var dateFormat: FrontendDateFormat
    public var timeZone: FrontendTimeZone
    public var firstWeekday: FrontendFirstWeekday

    /// The defaults are those of a user who never opened their profile: everything follows the
    /// language and times are local, as in the frontend's `connection-mixin.ts`.
    public init(
        language: String,
        numberFormat: FrontendNumberFormat = .language,
        timeFormat: FrontendTimeFormat = .language,
        dateFormat: FrontendDateFormat = .language,
        timeZone: FrontendTimeZone = .local,
        firstWeekday: FrontendFirstWeekday = .language
    ) {
        self.language = language
        self.numberFormat = numberFormat
        self.timeFormat = timeFormat
        self.dateFormat = dateFormat
        self.timeZone = timeZone
        self.firstWeekday = firstWeekday
    }

    /// Reads the value the server returns for `frontend/get_user_data` with key `language`.
    ///
    /// A field the server does not have takes the default of
    /// ``init(language:numberFormat:timeFormat:dateFormat:timeZone:firstWeekday:)``;
    /// a field holding a value this package does not know becomes that field's `unknown`.
    ///
    /// - Parameters:
    ///   - userData: The stored value, or `nil` when the user has none.
    ///   - fallbackLanguage: The language to use when the stored value names none, usually the one
    ///     the app or the server is in.
    public init(userData: [String: Any]?, fallbackLanguage: String) {
        func string(_ key: FrontendLocaleKey) -> String? {
            userData?[key.rawValue] as? String
        }
        let language = string(.language).flatMap { $0.isEmpty ? nil : $0 }
        self.init(
            language: language ?? fallbackLanguage,
            numberFormat: string(.numberFormat).map(FrontendNumberFormat.init(serverValue:)) ?? .language,
            timeFormat: string(.timeFormat).map(FrontendTimeFormat.init(serverValue:)) ?? .language,
            dateFormat: string(.dateFormat).map(FrontendDateFormat.init(serverValue:)) ?? .language,
            timeZone: string(.timeZone).map(FrontendTimeZone.init(serverValue:)) ?? .local,
            firstWeekday: string(.firstWeekday).map(FrontendFirstWeekday.init(serverValue:)) ?? .language
        )
    }
}
