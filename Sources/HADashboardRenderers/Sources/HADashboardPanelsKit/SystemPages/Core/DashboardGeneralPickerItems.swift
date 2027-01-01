import HADashboardUIKit
import SwiftUI

/// What the pickers of the home's information offer, named as the frontend's pickers name them
/// (`ha-timezone-picker`, `ha-currency-picker`, `ha-country-picker`, `ha-language-picker`).
enum DashboardGeneralPickerItems {
    /// Every time zone the device knows, and `UTC`: its offset and name over its identifier, as the
    /// frontend writes "+01:00 Central European Time" over "Europe/Amsterdam". The offset is the
    /// one at `date`.
    static func timeZones(locale: Locale, at date: Date) -> [HAPickerItem] {
        var identifiers = TimeZone.knownTimeZoneIdentifiers
        if !identifiers.contains("UTC") {
            identifiers.append("UTC")
        }
        return identifiers.compactMap { identifier in
            guard let zone = TimeZone(identifier: identifier) else {
                return nil
            }
            let name = zone.localizedName(for: .generic, locale: locale) ?? identifier
            return HAPickerItem(
                id: identifier,
                primary: "\(offset(zone.secondsFromGMT(for: date))) \(name)",
                secondary: identifier
            )
        }
    }

    /// "+01:00", "-03:30".
    static func offset(_ seconds: Int) -> String {
        let minutes = abs(seconds) / 60
        return String(format: "%@%02d:%02d", seconds < 0 ? "-" : "+", minutes / 60, minutes % 60)
    }

    /// The frontend's currencies, "Euro (€)" over "EUR", by name.
    static func currencies(locale: Locale) -> [HAPickerItem] {
        FrontendCurrencies.codes
            .map { code in
                let name = locale.localizedString(forCurrencyCode: code) ?? code
                return HAPickerItem(id: code, primary: "\(name) (\(symbol(of: code, locale: locale)))", secondary: code)
            }
            .sorted { $0.primary.localizedCaseInsensitiveCompare($1.primary) == .orderedAscending }
    }

    private static func symbol(of code: String, locale: Locale) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        return formatter.currencySymbol ?? code
    }

    /// The frontend's countries, their name over their code, by name; a country is also found by
    /// its English name.
    static func countries(locale: Locale) -> [HAPickerItem] {
        let english = Locale(identifier: "en")
        return FrontendCountries.codes
            .map { code in
                let name = locale.localizedString(forRegionCode: code) ?? code
                let englishName = english.localizedString(forRegionCode: code) ?? code
                return HAPickerItem(
                    id: code,
                    primary: name,
                    secondary: code,
                    searchTerms: englishName == name ? [] : [englishName]
                )
            }
            .sorted { $0.primary.localizedCaseInsensitiveCompare($1.primary) == .orderedAscending }
    }

    /// The languages the frontend is translated into, each by the name it calls itself.
    static var languages: [HAPickerItem] {
        FrontendLanguage.all.map { HAPickerItem(id: $0.code, primary: $0.nativeName, secondary: $0.code) }
    }
}
