import HADashboardUIKit
import SwiftUI

/// The user's theme (`ha-theme-settings`): the theme, its mode, and the colours it leaves to them.
/// What the theme decides itself is shown but cannot be changed, and says so.
struct DashboardProfileThemeSections<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject var model: DashboardProfileModel<Host>

    var body: some View {
        let theme = ProfileThemeOptions(
            themes: model.themes,
            saved: model.userData[.theme],
            isDark: colorScheme == .dark,
            language: model.locale.language
        )
        Section {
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
            if theme.showsOptions {
                mode(theme)
            }
        } header: {
            Text(strings.profileTheme)
        }
        if theme.showsOptions {
            colors(theme)
        }
    }

    private func mode(_ theme: ProfileThemeOptions) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Text(strings.profileThemeMode)
            Picker(strings.profileThemeMode, selection: Binding<ProfileThemeMode?>(
                get: { theme.mode },
                set: {
                    if let mode = $0 {
                        save(.themeMode(mode))
                    }
                }
            )) {
                Text(strings.profileThemeAuto).tag(ProfileThemeMode?.some(.auto))
                Text(strings.profileThemeLight).tag(ProfileThemeMode?.some(.light))
                Text(strings.profileThemeDark).tag(ProfileThemeMode?.some(.dark))
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .disabled(theme.modeSupport != .both)
            if let reason = modeReason(theme) {
                Text(reason)
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
            }
        }
    }

    private func colors(_ theme: ProfileThemeOptions) -> some View {
        Section {
            ColorPicker(strings.profilePrimaryColor, selection: Binding(
                get: { theme.primaryColor.swiftUIColor },
                set: { save(.primaryColor(ThemeColor($0)), after: Self.colorSaveDelay) }
            ), supportsOpacity: false)
                .disabled(theme.setsPrimaryColor)
            ColorPicker(strings.profileAccentColor, selection: Binding(
                get: { theme.accentColor.swiftUIColor },
                set: { save(.accentColor(ThemeColor($0)), after: Self.colorSaveDelay) }
            ), supportsOpacity: false)
                .disabled(theme.setsAccentColor)
            if theme.canResetColors {
                Button(strings.profileThemeReset) {
                    save(.resetColors)
                }
            }
        } header: {
            Text(strings.profileThemeCustomColors)
        } footer: {
            if let reason = colorsReason(theme) {
                Text(reason)
            }
        }
    }

    /// Why no mode can be chosen; `nil` when one can.
    private func modeReason(_ theme: ProfileThemeOptions) -> String? {
        switch theme.modeSupport {
        case .both: nil
        case .light: strings.profileThemeOnlyLight(theme.drawnTheme)
        case .dark: strings.profileThemeOnlyDark(theme.drawnTheme)
        case .fixed: strings.profileThemeFixedColors(theme.drawnTheme)
        }
    }

    /// Which colours the theme sets itself; `nil` when it leaves both to the user.
    private func colorsReason(_ theme: ProfileThemeOptions) -> String? {
        switch (theme.setsPrimaryColor, theme.setsAccentColor) {
        case (true, true): strings.profileThemeSetsBothColors(theme.drawnTheme)
        case (true, false): strings.profileThemeSetsPrimaryColor(theme.drawnTheme)
        case (false, true): strings.profileThemeSetsAccentColor(theme.drawnTheme)
        case (false, false): nil
        }
    }

    private func save(_ change: ProfileUserDataChange, after delay: Duration? = nil) {
        model.save(change, after: delay, failureTitle: strings.profileThemeSaveFailed)
    }

    /// What the frontend calls its own theme in the picker, in every language.
    private static var frontendThemeName: String {
        "Home Assistant"
    }

    /// How long a colour stands still before it is saved.
    private static var colorSaveDelay: Duration {
        .milliseconds(600)
    }

    private static var themesURL: URL {
        URL(string: "https://www.home-assistant.io/integrations/frontend/#defining-themes")!
    }
}

#Preview {
    let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())
    NavigationStack {
        List {
            DashboardProfileThemeSections(model: model)
        }
        .task {
            await model.loadPreferences()
        }
    }
}
