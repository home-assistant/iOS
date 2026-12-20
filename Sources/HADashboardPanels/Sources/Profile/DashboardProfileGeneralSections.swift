import HADashboardUI
import HAEntityDisplay
import SwiftUI

/// The profile's general tab (`ha-profile-section-general`), as sections of the page's list: who
/// is signed in, the preferences saved with their account (language, theme, default dashboard),
/// and how dates, times and numbers are written. What the frontend keeps per browser has no place
/// in the app and is left out.
///
/// A change is saved to the server at once, the whole value under its key as the frontend saves
/// it, and the host reads the pages' wording and theme again after it.
struct DashboardProfileGeneralSections<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject var model: DashboardProfileModel<Host>
    let user: ProfileUser
    @State private var isConfirmingLogOut = false

    var body: some View {
        let locale = model.locale
        let formats = DashboardProfileFormatOptions(
            strings: strings,
            locale: locale,
            configuration: model.serverConfiguration,
            now: Date()
        )
        let saved = model.userData[.language]
        let theme = ProfileThemeOptions(
            themes: model.themes,
            saved: model.userData[.theme],
            isDark: colorScheme == .dark,
            language: locale.language
        )
        let core = model.userData[.core]

        Section {
            Text(user.isOwner
                ? strings.profileCurrentUser(user.name) + " " + strings.profileIsOwner
                : strings.profileCurrentUser(user.name))
            Button(strings.profileLogOut, role: .destructive) {
                isConfirmingLogOut = true
            }
            .confirmationDialog(
                strings.profileLogOutTitle,
                isPresented: $isConfirmingLogOut,
                titleVisibility: .visible
            ) {
                Button(strings.profileLogOut, role: .destructive) {
                    model.host.logOut()
                }
                Button(strings.cancelLabel, role: .cancel) {}
            } message: {
                Text(strings.profileLogOutText)
            }
        } header: {
            Text(user.name)
        }

        if model.hasLoadedPreferences {
            Section {
                Text(strings.profileUserPreferencesDetail)
                    .font(.footnote)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                DashboardProfileChoiceRow(
                    title: strings.profileLanguage,
                    description: nil,
                    options: formats.languages(),
                    selection: saved?["language"]?.stringValue ?? locale.language,
                    onSelect: { save(.locale(.language, $0)) }
                )
                Link(strings.profileHelpTranslating, destination: Self.translationsURL)
                DashboardProfileChoiceRow(
                    title: strings.profileTheme,
                    description: theme.hasThemes ? nil : strings.profileThemeNoThemes,
                    options: [
                        DashboardProfileOption(id: "", title: strings.profileThemeUseDefault),
                        DashboardProfileOption(id: DashboardThemes.defaultName, title: Self.frontendThemeName),
                    ] + theme.names.map { DashboardProfileOption(id: $0, title: $0) },
                    selection: theme.selection ?? "",
                    isDisabled: !theme.hasThemes,
                    onSelect: { save(.theme($0.isEmpty ? nil : $0)) }
                )
                Link(strings.profileThemeLearnMore, destination: Self.themesURL)
                if theme.showsMode {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                        Text(strings.profileThemeMode)
                        Picker(strings.profileThemeMode, selection: Binding(
                            get: { theme.mode },
                            set: { save(.themeMode($0)) }
                        )) {
                            Text(strings.profileThemeAuto).tag(ProfileThemeMode.auto)
                            Text(strings.profileThemeLight).tag(ProfileThemeMode.light)
                            Text(strings.profileThemeDark).tag(ProfileThemeMode.dark)
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                    }
                }
                if theme.showsColors {
                    ColorPicker(strings.profilePrimaryColor, selection: Binding(
                        get: { theme.primaryColor.swiftUIColor },
                        set: { save(.primaryColor(ThemeColor($0)), after: Self.colorSaveDelay) }
                    ), supportsOpacity: false)
                    ColorPicker(strings.profileAccentColor, selection: Binding(
                        get: { theme.accentColor.swiftUIColor },
                        set: { save(.accentColor(ThemeColor($0)), after: Self.colorSaveDelay) }
                    ), supportsOpacity: false)
                    if theme.hasChosenColors {
                        Button(strings.profileThemeReset) {
                            save(.resetColors)
                        }
                    }
                }
                DashboardProfileChoiceRow(
                    title: strings.profileDashboard,
                    description: strings.profileDashboardDescription,
                    options: dashboardOptions(selection: core?["default_panel"]?.stringValue),
                    selection: core?["default_panel"]?.stringValue ?? Self.systemDashboard,
                    onSelect: { save(.defaultPanel($0 == Self.systemDashboard ? nil : $0)) }
                )
                HStack {
                    Text(strings.profileCustomizeSidebar)
                    Spacer(minLength: DesignSystem.Spaces.one)
                    Button(strings.profileEdit) {
                        model.host.presentUnavailable(strings.profileCustomizeSidebar)
                    }
                    .buttonStyle(.borderless)
                }
                if user.isAdmin {
                    Toggle(isOn: Binding(
                        get: { core?["showEntityIdPicker"]?.boolValue ?? false },
                        set: { save(.showEntityIdPicker($0)) }
                    )) {
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                            Text(strings.profileEntityIdPicker)
                            Text(strings.profileEntityIdPickerDescription)
                                .font(.footnote)
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                        }
                    }
                }
            } header: {
                Text(strings.profileUserPreferences)
            }

            Section {
                Text(strings.profileLocalizationDetail)
                    .font(.footnote)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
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
                Text(strings.profileLocalization)
            }
        } else {
            Section {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func save(_ change: ProfileUserDataChange, after delay: Duration? = nil) {
        model.save(
            change,
            after: delay,
            failureTitle: change.key == .theme ? strings.profileThemeSaveFailed : strings.errorLabel
        )
    }

    /// The system's choice, the server's own dashboards, then the user's; the one saved is offered
    /// too when it is none of them.
    private func dashboardOptions(selection: String?) -> [DashboardProfileOption] {
        let choices = ProfileDashboardChoice.builtIn(panels: model.panels)
            + ProfileDashboardChoice.userDashboards(model.dashboards, isAdmin: user.isAdmin)
        var options = [DashboardProfileOption(id: Self.systemDashboard, title: strings.profileDashboardSystem)]
        options += choices.map { choice in
            let title = switch choice.kind {
            case let .builtIn(dashboard): title(of: dashboard)
            case let .user(title): title
            }
            return DashboardProfileOption(id: choice.urlPath, title: title)
        }
        if let selection, !options.contains(where: { $0.id == selection }) {
            let title = selection == ProfileDashboardChoice.lovelace ? strings.profileDashboardLovelace : selection
            options.append(DashboardProfileOption(id: selection, title: title))
        }
        return options
    }

    private func title(of dashboard: ProfileBuiltInDashboard) -> String {
        switch dashboard {
        case .home: strings.profileDashboardHome
        case .light: strings.profileDashboardLight
        case .security: strings.profileDashboardSecurity
        case .climate: strings.profileDashboardClimate
        case .energy: strings.profileDashboardEnergy
        case .maintenance: strings.profileDashboardMaintenance
        }
    }

    /// The days' names in the user's language, from Sunday.
    private func weekdayNames(language: String) -> [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: language)
        return calendar.standaloneWeekdaySymbols
    }

    /// The value saved for "Auto (use system settings)": none at all.
    private static var systemDashboard: String {
        ""
    }

    /// What the frontend calls its own theme in the picker, in every language.
    private static var frontendThemeName: String {
        "Home Assistant"
    }

    /// How long a colour stands still before it is saved.
    private static var colorSaveDelay: Duration {
        .milliseconds(600)
    }

    private static var translationsURL: URL {
        URL(string: "https://developers.home-assistant.io/docs/translations/")!
    }

    private static var themesURL: URL {
        URL(string: "https://www.home-assistant.io/integrations/frontend/#defining-themes")!
    }
}

#Preview {
    let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())
    NavigationStack {
        List {
            DashboardProfileGeneralSections(
                model: model,
                user: ProfileUser(id: "preview", name: "Alex Johnson", isOwner: true, isAdmin: true)
            )
        }
        .listStyle(.insetGrouped)
        .task {
            await model.loadPreferences()
        }
    }
}
