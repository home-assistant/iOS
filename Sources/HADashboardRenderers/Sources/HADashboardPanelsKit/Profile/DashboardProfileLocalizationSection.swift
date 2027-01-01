import HADashboardUIKit
import HAEntityDisplayKit
import SwiftUI

/// The user's language, and how dates, times and numbers are written for them
/// (`ha-profile-section-localization`), saved with their account. The host reads the pages' wording
/// again after a change.
struct DashboardProfileLocalizationSection<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var model: DashboardProfileModel<Host>

    var body: some View {
        let locale = model.locale
        let formats = DashboardProfileFormatOptions(
            strings: strings,
            locale: locale,
            configuration: model.serverConfiguration,
            now: Date()
        )
        let saved = model.userData[.language]
        Section {
            DashboardProfileChoiceRow(
                title: strings.profileLanguage,
                description: nil,
                options: formats.languages(),
                selection: saved?["language"]?.stringValue ?? locale.language,
                onSelect: { save(.locale(.language, $0)) }
            )
            Link(strings.profileHelpTranslating, destination: Self.translationsURL)
            DashboardProfileChoiceRow(
                title: strings.profileTimeZone,
                description: strings.profileTimeZoneDescription,
                options: formats.timeZones(),
                selection: saved?["time_zone"]?.stringValue ?? locale.timeZone.rawValue,
                onSelect: { save(.locale(.timeZone, $0)) }
            )
            DashboardProfileChoiceRow(
                title: strings.profileNumberFormat,
                description: strings.profileNumberFormatDescription,
                options: formats.numberFormats(),
                selection: saved?["number_format"]?.stringValue ?? locale.numberFormat.rawValue,
                onSelect: { save(.locale(.numberFormat, $0)) }
            )
            DashboardProfileChoiceRow(
                title: strings.profileTimeFormat,
                description: strings.profileTimeFormatDescription,
                options: formats.timeFormats(),
                selection: saved?["time_format"]?.stringValue ?? locale.timeFormat.rawValue,
                onSelect: { save(.locale(.timeFormat, $0)) }
            )
            DashboardProfileChoiceRow(
                title: strings.profileDateFormat,
                description: strings.profileDateFormatDescription,
                options: formats.dateFormats(),
                selection: saved?["date_format"]?.stringValue ?? locale.dateFormat.rawValue,
                onSelect: { save(.locale(.dateFormat, $0)) }
            )
            DashboardProfileChoiceRow(
                title: strings.profileFirstWeekday,
                description: strings.profileFirstWeekdayDescription,
                options: formats.firstWeekdays(weekdayNames: weekdayNames(language: locale.language)),
                selection: saved?["first_weekday"]?.stringValue ?? locale.firstWeekday.rawValue,
                onSelect: { save(.locale(.firstWeekday, $0)) }
            )
        } header: {
            Text(strings.profileLocalizationDetail)
                .haFont(.subheadline)
                .textCase(nil)
        }
    }

    private func save(_ change: ProfileUserDataChange) {
        model.save(change, failureTitle: strings.errorLabel)
    }

    /// The days' names in the user's language, from Sunday.
    private func weekdayNames(language: String) -> [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: language)
        return calendar.standaloneWeekdaySymbols
    }

    private static var translationsURL: URL {
        URL(string: "https://developers.home-assistant.io/docs/translations/")!
    }
}

#Preview {
    let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())
    NavigationStack {
        List {
            DashboardProfileLocalizationSection(model: model)
        }
        .task {
            await model.loadPreferences()
        }
    }
}
