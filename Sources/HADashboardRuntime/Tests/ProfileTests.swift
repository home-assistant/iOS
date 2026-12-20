import Foundation
@testable import HADashboardRuntime
import HAEntityDisplay
import Testing

/// The profile: what it reads of the server, and what it saves and sends, as the frontend does.
struct ProfileTests {
    // MARK: - Vocabularies

    @Test func vocabulariesAreNamedAsTheServerAndTheFrontendNameThem() {
        #expect(ProfileTab.allCases.map(\.rawValue) == ["general", "security"])
        #expect(RefreshTokenType.allCases.map(\.rawValue) == ["normal", "long_lived_access_token", "unknown"])
        #expect(RefreshTokenClient.allCases.map(\.rawValue) == [
            "https://home-assistant.io/iOS",
            "https://home-assistant.io/android",
            "unknown",
        ])
        #expect(ProfileThemeMode.allCases.map(\.rawValue) == ["auto", "light", "dark"])
        #expect(ProfileBuiltInDashboard.allCases.map(\.rawValue) == [
            "home", "light", "security", "climate", "energy", "maintenance",
        ])
        #expect(FrontendUserDataKey.allCases.map(\.rawValue) == ["language", "theme", "core"])
    }

    @Test func anUnmappedValueIsUnknown() {
        #expect(RefreshTokenType(serverValue: "system") == .unknown)
        #expect(RefreshTokenType(serverValue: "long_lived_access_token") == .longLivedAccessToken)
        #expect(RefreshTokenClient(clientId: "https://example.com/") == .unknown)
        #expect(RefreshTokenClient(clientId: "https://home-assistant.io/android") == .android)
    }

    @Test func theTabIsTheLastPartOfTheAddress() {
        #expect(ProfileTab(address: "/profile") == .general)
        #expect(ProfileTab(address: "/profile/general") == .general)
        #expect(ProfileTab(address: "/profile/security") == .security)
        #expect(ProfileTab(address: "/profile/security?edit=1") == .security)
        #expect(ProfileTab(address: "/profile/unknown") == .general)
        #expect(ProfileTab(address: nil) == .general)
        #expect(ProfileTab.security.address == "/profile/security")
    }

    @Test func theModeIsTheDarkField() {
        #expect(ProfileThemeMode(dark: nil) == .auto)
        #expect(ProfileThemeMode(dark: false) == .light)
        #expect(ProfileThemeMode(dark: true) == .dark)
        #expect(ProfileThemeMode.allCases.map(\.dark) == [nil, false, true])
    }

    // MARK: - Reading

    @Test func theUserIsReadAsTheServerSendsThem() throws {
        let user = try #require(ProfileUser(value: [
            "id": "abc",
            "name": "Paulus",
            "is_owner": true,
            "is_admin": true,
            "credentials": [["auth_provider_type": "homeassistant", "auth_provider_id": .null]],
            "mfa_modules": [
                ["id": "totp", "name": "Authenticator app", "enabled": false],
                ["id": "notify", "name": "Notify", "enabled": true],
                ["name": "No id"],
            ],
        ]))
        #expect(user == ProfileUser(
            id: "abc",
            name: "Paulus",
            isOwner: true,
            isAdmin: true,
            hasHomeAssistantCredentials: true,
            mfaModules: [
                ProfileMFAModule(id: "totp", name: "Authenticator app", isEnabled: false),
                ProfileMFAModule(id: "notify", name: "Notify", isEnabled: true),
            ]
        ))
    }

    @Test func aUserSignedInElsewhereHasNoPasswordToChange() throws {
        let user = try #require(ProfileUser(value: [
            "id": "abc",
            "name": "Guest",
            "credentials": [["auth_provider_type": "trusted_networks"]],
        ]))
        #expect(user == ProfileUser(id: "abc", name: "Guest"))
        #expect(ProfileUser(value: ["name": "No id"]) == nil)
    }

    @Test func tokensAreReadAsTheServerSendsThem() throws {
        let token = try #require(RefreshToken(value: [
            "id": "t1",
            "client_id": "https://home-assistant.io/iOS",
            "client_name": .null,
            "client_icon": .null,
            "type": "normal",
            "created_at": "2026-12-01T10:00:00.500000+00:00",
            "expire_at": "2027-03-01T10:00:00+00:00",
            "last_used_at": "2026-12-18T09:00:00+00:00",
            "last_used_ip": "192.0.2.4",
            "is_current": true,
        ]))
        #expect(token == RefreshToken(
            id: "t1",
            clientId: "https://home-assistant.io/iOS",
            type: .normal,
            createdAt: Date(timeIntervalSince1970: 1_796_119_200.5),
            expiresAt: Date(timeIntervalSince1970: 1_803_895_200),
            lastUsedAt: Date(timeIntervalSince1970: 1_797_584_400),
            lastUsedIP: "192.0.2.4",
            isCurrent: true
        ))
        #expect(token.client == .iOS)
    }

    @Test func sessionsAreTheMostRecentlyUsedFirstAndAccessTokensTheNewestFirst() {
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let tokens = [
            RefreshToken(id: "old", clientId: "a", lastUsedAt: date),
            RefreshToken(id: "never", clientId: "b"),
            RefreshToken(id: "llat1", clientId: "c", clientName: "Script", type: .longLivedAccessToken),
            RefreshToken(id: "recent", clientId: "d", lastUsedAt: date.addingTimeInterval(60)),
            RefreshToken(id: "never2", clientId: "e"),
            RefreshToken(id: "llat2", clientId: "f", clientName: "Node-RED", type: .longLivedAccessToken),
            RefreshToken(id: "system", clientId: "g", type: .unknown),
        ]
        #expect(RefreshToken.sessions(tokens).map(\.id) == ["recent", "old", "never", "never2"])
        #expect(RefreshToken.accessTokens(tokens).map(\.id) == ["llat2", "llat1"])
        #expect(RefreshToken.list(from: [["id": "a", "type": "normal"], ["type": "normal"]]).map(\.id) == ["a"])
    }

    @Test func theDashboardsAreTheServersThenTheUsers() {
        let panels: HADashboardValue = [
            "energy": ["url_path": "energy", "icon": "mdi:lightning-bolt", "component_name": "energy"],
            "home": ["url_path": "home", "icon": "mdi:home", "component_name": "home"],
            "map": ["url_path": "map", "icon": "mdi:map", "component_name": "lovelace"],
        ]
        #expect(ProfileDashboardChoice.builtIn(panels: panels) == [
            ProfileDashboardChoice(urlPath: "home", kind: .builtIn(.home), icon: "mdi:home"),
            ProfileDashboardChoice(urlPath: "energy", kind: .builtIn(.energy), icon: "mdi:lightning-bolt"),
        ])
        let dashboards: HADashboardValue = [
            ["url_path": "dashboard-rooms", "title": "Rooms", "icon": "mdi:sofa", "require_admin": false],
            ["url_path": "dashboard-admin", "title": "Admin", "require_admin": true],
            ["url_path": "dashboard-plain", "title": "Plain"],
        ]
        #expect(ProfileDashboardChoice.userDashboards(dashboards, isAdmin: false) == [
            ProfileDashboardChoice(urlPath: "dashboard-rooms", kind: .user(title: "Rooms"), icon: "mdi:sofa"),
            ProfileDashboardChoice(urlPath: "dashboard-plain", kind: .user(title: "Plain"), icon: "mdi:view-dashboard"),
        ])
        #expect(ProfileDashboardChoice.userDashboards(dashboards, isAdmin: true).map(\.urlPath) == [
            "dashboard-rooms", "dashboard-admin", "dashboard-plain",
        ])
    }

    @Test func aLanguageIsMatchedByItsTagOrItsLanguage() {
        #expect(FrontendLanguage.matching("pt_BR")?.code == "pt-BR")
        #expect(FrontendLanguage.matching("en-gb")?.code == "en-GB")
        #expect(FrontendLanguage.matching("nl-BE")?.code == "nl")
        #expect(FrontendLanguage.matching("xx") == nil)
        #expect(FrontendLanguage.all.count == 64)
        #expect(Set(FrontendLanguage.all.map(\.code)).count == FrontendLanguage.all.count)
    }

    // MARK: - Themes

    @Test func theFrontendsOwnThemeHasAModeAndColours() {
        let themes = DashboardThemes(themes: ["ocean": .init(variables: [:]), "Dusk": .init(variables: [:])])
        let options = ProfileThemeOptions(themes: themes, saved: nil, isDark: false, language: "en")
        #expect(options.names == ["Dusk", "ocean"])
        #expect(options.selection == nil)
        #expect(options.mode == .auto)
        #expect(options.showsMode)
        #expect(options.showsColors)
        #expect(options.primaryColor == ProfileThemeOptions.defaultPrimaryColor)
        #expect(!options.hasChosenColors)
    }

    @Test func aThemeWithoutModesHasNeither() {
        let themes = DashboardThemes(themes: [
            "ocean": .init(variables: [:]),
            "both": .init(variables: [:], light: [:], dark: [:]),
        ])
        let ocean = ProfileThemeOptions(themes: themes, saved: ["theme": "ocean"], isDark: false, language: "en")
        #expect(ocean.selection == "ocean")
        #expect(!ocean.showsMode)
        #expect(!ocean.showsColors)
        let both = ProfileThemeOptions(
            themes: themes,
            saved: ["theme": "both", "dark": true, "primaryColor": "#ff0000"],
            isDark: false,
            language: "en"
        )
        #expect(both.showsMode)
        #expect(both.mode == .dark)
        #expect(!both.showsColors)
        #expect(both.hasChosenColors)
        #expect(both.primaryColor == ThemeColor(red: 255, green: 0, blue: 0))
    }

    @Test func theDefaultThemeHasAModeWhenTheServerHasOneForEach() {
        let themes = DashboardThemes(
            themes: ["night": .init(variables: [:])],
            defaultTheme: "night",
            defaultDarkTheme: "night"
        )
        // "Use default theme", chosen.
        #expect(ProfileThemeOptions(themes: themes, saved: ["theme": ""], isDark: true, language: "en").showsMode)
        // Never chosen.
        #expect(!ProfileThemeOptions(themes: themes, saved: nil, isDark: true, language: "en").showsMode)
    }

    @Test func aPrimaryColourIsKeptReadable() {
        let navy = ThemeColor(red: 0, green: 0, blue: 128)
        let normalized = navy.normalizedLuminance
        #expect(abs(ThemeColorMath.luminance(normalized) - 0.3) < 0.02)
        let pale = ThemeColor(red: 255, green: 250, blue: 240)
        #expect(abs(ThemeColorMath.luminance(pale.normalizedLuminance) - 0.6) < 0.02)
        let readable = ThemeColor(red: 255, green: 152, blue: 0)
        #expect(readable.normalizedLuminance == readable)
    }

    // MARK: - Saving

    @Test func aFormatIsSavedWithTheWholeLocale() {
        let saved: HADashboardValue = ["language": "nl", "number_format": "future_format", "extra": "dropped"]
        let change = ProfileUserDataChange.locale(.timeFormat, FrontendTimeFormat.twentyFour.rawValue)
        #expect(change.key == .language)
        #expect(change.applied(to: saved, fallbackLanguage: "en") == [
            "language": "nl",
            // A value this app does not know is saved back as it came.
            "number_format": "future_format",
            "time_format": "24",
            "date_format": "language",
            "time_zone": "local",
            "first_weekday": "language",
        ])
    }

    @Test func aLanguageIsSavedOverTheDefaults() {
        let change = ProfileUserDataChange.locale(.language, "de")
        #expect(change.applied(to: nil, fallbackLanguage: "en") == [
            "language": "de",
            "number_format": "language",
            "time_format": "language",
            "date_format": "language",
            "time_zone": "local",
            "first_weekday": "language",
        ])
        #expect(ProfileUserDataChange.locale(.timeZone, "server").applied(to: nil, fallbackLanguage: "fr")["language"]
            == "fr")
    }

    @Test func aThemeIsSavedOverWhatWasChosen() {
        let saved: HADashboardValue = [
            "theme": "default",
            "dark": true,
            "primaryColor": "#ff0000",
            "accentColor": "#00ff00",
        ]
        #expect(ProfileUserDataChange.theme("ocean").applied(to: saved, fallbackLanguage: "en") == [
            "theme": "ocean", "dark": true,
        ])
        #expect(ProfileUserDataChange.theme(nil).applied(to: saved, fallbackLanguage: "en") == [
            "theme": "", "dark": true,
        ])
        #expect(ProfileUserDataChange.themeMode(.auto).applied(to: saved, fallbackLanguage: "en") == [
            "theme": "default", "primaryColor": "#ff0000", "accentColor": "#00ff00",
        ])
        #expect(ProfileUserDataChange.themeMode(.light).applied(to: nil, fallbackLanguage: "en") == ["dark": false])
        #expect(ProfileUserDataChange.resetColors.applied(to: saved, fallbackLanguage: "en") == [
            "theme": "default", "dark": true,
        ])
        #expect(ProfileUserDataChange.accentColor(ThemeColor(red: 0, green: 0, blue: 255))
            .applied(to: nil, fallbackLanguage: "en") == ["accentColor": "#0000ff"])
        #expect(ProfileUserDataChange.primaryColor(ThemeColor(red: 255, green: 152, blue: 0))
            .applied(to: nil, fallbackLanguage: "en") == ["primaryColor": "#ff9800"])
        #expect(ProfileUserDataChange.resetColors.key == .theme)
    }

    @Test func theDefaultDashboardIsSavedWithTheRestOfCore() {
        let saved: HADashboardValue = ["showEntityIdPicker": true, "default_panel": "energy"]
        let change = ProfileUserDataChange.defaultPanel("dashboard-rooms")
        #expect(change.key == .core)
        #expect(change.applied(to: saved, fallbackLanguage: "en") == [
            "showEntityIdPicker": true, "default_panel": "dashboard-rooms",
        ])
        #expect(ProfileUserDataChange.defaultPanel(nil).applied(to: saved, fallbackLanguage: "en") == [
            "showEntityIdPicker": true,
        ])
        #expect(ProfileUserDataChange.showEntityIdPicker(false).applied(to: saved, fallbackLanguage: "en") == [
            "showEntityIdPicker": false, "default_panel": "energy",
        ])
    }

    @Test func requestsCarryTheFieldsTheFrontendSends() {
        #expect(ProfileServerRequest.currentUser.data == [:])
        #expect(ProfileServerRequest.userData(.core).data == ["key": "core"])
        #expect(ProfileServerRequest.saveUserData(.theme, ["theme": "ocean"]).data == [
            "key": "theme", "value": ["theme": "ocean"],
        ])
        #expect(ProfileServerRequest.changePassword(current: "old", new: "new").data == [
            "current_password": "old", "new_password": "new",
        ])
        #expect(ProfileServerRequest.deleteRefreshToken(id: "t1").data == ["refresh_token_id": "t1"])
        #expect(ProfileServerRequest.deleteAllRefreshTokens(type: .normal, includingCurrent: false).data == [
            "token_type": "normal", "delete_current_token": false,
        ])
        #expect(ProfileServerRequest.deleteAllRefreshTokens(type: nil, includingCurrent: false).data == [
            "delete_current_token": false,
        ])
        #expect(ProfileServerRequest.setRefreshTokenExpiry(id: "t1", isEnabled: true).data == [
            "refresh_token_id": "t1", "enable_expiry": true,
        ])
        #expect(ProfileServerRequest.createLongLivedAccessToken(name: "Script").data == [
            "lifespan": 3650, "client_name": "Script",
        ])
        #expect(ProfileServerRequest.disableMFAModule(id: "totp").data == ["mfa_module_id": "totp"])
    }

    @Test func onlySavingTheLanguageOrTheThemeChangesHowPagesAreDrawn() {
        #expect(ProfileServerRequest.saveUserData(.language, [:]).changesHowPagesAreDrawn)
        #expect(ProfileServerRequest.saveUserData(.theme, [:]).changesHowPagesAreDrawn)
        #expect(!ProfileServerRequest.saveUserData(.core, [:]).changesHowPagesAreDrawn)
        #expect(!ProfileServerRequest.userData(.language).changesHowPagesAreDrawn)
    }
}
