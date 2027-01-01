import Foundation
import HADashboardUIKit
import HAEntityDisplayKit

/// The values the profile's language and format rows offer, named and shown at work as the
/// frontend's rows show them (`ha-pick-*-row`): a number, a time or a date written each way, in the
/// user's language.
struct DashboardProfileFormatOptions {
    let strings: DashboardPanelStrings
    /// The user's language and formats, as saved.
    let locale: FrontendLocale
    let configuration: ServerConfiguration
    /// The moment the times and dates are written for.
    let now: Date

    /// The frontend's languages by the name each calls itself, in alphabetical order, each with
    /// its name in the user's language beneath when that is different.
    func languages() -> [DashboardProfileOption] {
        let userLocale = Locale(identifier: locale.language)
        return FrontendLanguage.all.map { language in
            let name = userLocale.localizedString(forIdentifier: language.code)
            return DashboardProfileOption(
                id: language.code,
                title: language.nativeName,
                detail: name == language.nativeName ? nil : name
            )
        }.sorted { $0.title.compare($1.title, options: .caseInsensitive, locale: userLocale) == .orderedAscending }
    }

    /// The number formats; the ones named after what they write show a number in the others' place.
    func numberFormats() -> [DashboardProfileOption] {
        [FrontendNumberFormat.language, .system, .commaDecimal, .decimalComma, .quoteDecimal, .spaceComma, .none]
            .map { format in
                var formatted = locale
                formatted.numberFormat = format
                let sample = try? NumberFormatting.formatNumber(.number(Self.sampleNumber), formatted)
                return switch format {
                case .language: DashboardProfileOption(
                        id: format.rawValue,
                        title: strings.profileFormatLanguage,
                        detail: sample
                    )
                case .system: DashboardProfileOption(
                        id: format.rawValue,
                        title: strings.profileFormatSystem,
                        detail: sample
                    )
                case .none: DashboardProfileOption(
                        id: format.rawValue,
                        title: strings.profileNumberFormatNone,
                        detail: sample
                    )
                case .commaDecimal: DashboardProfileOption(id: format.rawValue, title: "1,234,567.89")
                case .decimalComma: DashboardProfileOption(id: format.rawValue, title: "1.234.567,89")
                case .quoteDecimal: DashboardProfileOption(id: format.rawValue, title: "1'234'567.89")
                case .spaceComma: DashboardProfileOption(id: format.rawValue, title: "1\u{202F}234\u{202F}567,89")
                case .unknown: DashboardProfileOption(id: format.rawValue, title: format.rawValue)
                }
            }
    }

    func timeFormats() -> [DashboardProfileOption] {
        [FrontendTimeFormat.language, .system, .amPm, .twentyFour].map { format in
            var formatted = locale
            formatted.timeFormat = format
            let title = switch format {
            case .language: strings.profileFormatLanguage
            case .system: strings.profileFormatSystem
            case .amPm: strings.profileTimeFormat12
            case .twentyFour: strings.profileTimeFormat24
            case .unknown: format.rawValue
            }
            return DashboardProfileOption(
                id: format.rawValue,
                title: title,
                detail: TimeFormatting.formatTime(now, formatted, configuration)
            )
        }
    }

    func dateFormats() -> [DashboardProfileOption] {
        [FrontendDateFormat.language, .system, .dmy, .mdy, .ymd].map { format in
            var formatted = locale
            formatted.dateFormat = format
            let title = switch format {
            case .language: strings.profileFormatLanguage
            case .system: strings.profileFormatSystem
            case .dmy: strings.profileDateFormatDMY
            case .mdy: strings.profileDateFormatMDY
            case .ymd: strings.profileDateFormatYMD
            case .unknown: format.rawValue
            }
            return DashboardProfileOption(
                id: format.rawValue,
                title: title,
                detail: DateFormatting.formatDateNumeric(now, formatted, configuration)
            )
        }
    }

    /// Local or the server's, each with the zone it is named after and the moment written in it.
    func timeZones() -> [DashboardProfileOption] {
        [FrontendTimeZone.local, .server].map { option in
            var formatted = locale
            formatted.timeZone = option
            // The frontend replaces the first underscore of the zone's name only.
            let zone = TimeZoneResolution.resolveTimeZone(option, configuration.timeZone)
            let name = zone.range(of: "_").map { zone.replacingCharacters(in: $0, with: " ") } ?? zone
            let title = switch option {
            case .local: strings.profileTimeZoneLocal(name)
            case .server, .unknown: strings.profileTimeZoneServer(name)
            }
            return DashboardProfileOption(
                id: option.rawValue,
                title: title,
                detail: DateTimeFormatting.formatDateTimeNumeric(now, formatted, configuration)
            )
        }
    }

    /// The language's own first day, then the three the frontend offers by name.
    ///
    /// - Parameter weekdayNames: the days' names, from Sunday, as `Calendar` lists them.
    func firstWeekdays(weekdayNames: [String]) -> [DashboardProfileOption] {
        func name(_ day: FrontendFirstWeekday) -> String {
            let index: Int? = switch day {
            case .sunday: 0
            case .monday: 1
            case .tuesday: 2
            case .wednesday: 3
            case .thursday: 4
            case .friday: 5
            case .saturday: 6
            case .language, .unknown: nil
            }
            return index.flatMap { weekdayNames.indices.contains($0) ? weekdayNames[$0] : nil }
                ?? strings.profileFormatLanguage
        }
        return [FrontendFirstWeekday.language, .monday, .saturday, .sunday].map { day in
            DashboardProfileOption(
                id: day.rawValue,
                title: name(day),
                detail: day == .language ? name(FirstWeekdayResolution.firstWeekday(locale)) : nil
            )
        }
    }

    /// The number the number formats are shown on.
    static let sampleNumber = 1_234_567.89
}
